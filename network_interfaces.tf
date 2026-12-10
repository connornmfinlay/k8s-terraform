# Network layout (see MAAS "Network" tab on an existing k8s-maas GPU node
# for reference). Interface *names* below are intentionally left to MAAS's
# own discovery (see mgmt_nic_name/bond_nic0_name/bond_nic1_name in
# variables.tf) since they vary by hardware vendor - only MAC addresses are
# hardcoded from real hardware:
#
#   1G mgmt NIC (PXE)  --static IP-->  k8s-gpu-mgmt fabric, untagged
#                                      REDACTED_IP/23
#
#   100G bond_nic0 --\
#                      +--> bond0 (802.3ad) --> k8s-prod fabric, untagged
#   100G bond_nic1 --/                           |
#                                                 +--> bond0.3091 (VLAN 3091, "k8s-expanded-vms")
#                                                 |      \--> bond0-br3091 (bridge, no IP - workload/pod net)
#                                                 +--> bond0.3071 (VLAN 3071, "k8s-expanded-hosts")
#                                                        --IP (AUTO or pinned)--> REDACTED_IP/23
#
# Any other NICs discovered on the machine (a second port on each 100G add-in
# NIC, spare onboard LOM ports, etc.) are left unmanaged/disconnected - they
# are not declared here.
#
# A node with bond_nic1_mac_address unset (e.g. k8s-tgpu03, awaiting a
# hardware NIC swap as of 2025-09) skips the bond and everything built on it
# (VLANs/bridge/cluster link) - see local.nodes_with_bond below - and its OS
# deploy is skipped too (deploy.tf), so it stays commissioned with just its
# mgmt NIC and storage/RAID until the real MAC is filled in.
#
# ASSUMPTIONS to confirm before `terraform apply` (not verifiable from MAAS/
# BMC discovery alone):
#   - bond0 mode is 802.3ad (LACP) with the provider's default "slow" LACP
#     rate - confirm this matches the ToR switch's port-channel config.
#   - default_gateway on the mgmt link is derived from whether the
#     k8s-gpu-mgmt subnet has a gateway_ip set in MAAS (it doesn't, as
#     of 2025-09 - confirmed via a failed apply) - so no interface currently
#     carries the default route. Set one on the subnet in MAAS if that's
#     needed.

data "maas_fabric" "k8s_prod" {
  name = "k8s-prod"
}

data "maas_fabric" "gpu_mgmt" {
  name = "k8s-gpu-mgmt"
}

data "maas_vlan" "k8s_prod_untagged" {
  fabric = data.maas_fabric.k8s_prod.id
  vlan   = 0
}

data "maas_vlan" "gpu_mgmt_untagged" {
  fabric = data.maas_fabric.gpu_mgmt.id
  vlan   = 0
}

# VLAN 3091, "k8s-expanded-vms" - bridged, no IP (workload/pod net).
data "maas_vlan" "expanded_vms" {
  fabric = data.maas_fabric.k8s_prod.id
  vlan   = 3091
}

# VLAN 3071, "k8s-expanded-hosts" - static/AUTO IP.
data "maas_vlan" "expanded_hosts" {
  fabric = data.maas_fabric.k8s_prod.id
  vlan   = 3071
}

data "maas_subnet" "gpu_mgmt" {
  cidr = "REDACTED_IP/23"
}

data "maas_subnet" "expanded_hosts" {
  cidr = "REDACTED_IP/23"
}

# Nodes whose second 100G NIC MAC is known - the bond and everything built on
# it (VLANs/bridge/cluster link) only get created for these. A node missing
# bond_nic1_mac_address (e.g. awaiting a hardware swap) still gets its
# machine, mgmt NIC, and storage/RAID - just not the bond - until it's set.
locals {
  nodes_with_bond = {
    for k, v in var.nodes : k => v if v.bond_nic1_mac_address != null
  }
}

# PXE boot NIC + static mgmt IP (name left null - keeps MAAS's discovered name)
resource "maas_network_interface_physical" "mgmt" {
  for_each = var.nodes

  machine     = maas_machine.nodes[each.key].id
  mac_address = each.value.mgmt_mac_address
  name        = each.value.mgmt_nic_name
  vlan        = data.maas_vlan.gpu_mgmt_untagged.id
}

# bond0 member NICs - 100G. Both must be pinned to the same VLAN before they
# can be bonded (MAAS rejects bonding parents on different VLANs) - without
# this they each keep whatever they auto-discovered at commissioning, which
# need not match between two separate physical ports/switches.
resource "maas_network_interface_physical" "bond_nic0" {
  for_each = var.nodes

  machine     = maas_machine.nodes[each.key].id
  mac_address = each.value.bond_nic0_mac_address
  name        = each.value.bond_nic0_name
  vlan        = data.maas_vlan.k8s_prod_untagged.id
}

resource "maas_network_interface_physical" "bond_nic1" {
  for_each = local.nodes_with_bond

  machine     = maas_machine.nodes[each.key].id
  mac_address = each.value.bond_nic1_mac_address
  name        = each.value.bond_nic1_name
  vlan        = data.maas_vlan.k8s_prod_untagged.id
}

resource "maas_network_interface_bond" "bond0" {
  for_each = local.nodes_with_bond

  machine   = maas_machine.nodes[each.key].id
  name      = "bond0"
  bond_mode = "802.3ad"
  vlan      = data.maas_vlan.k8s_prod_untagged.id
  parents = [
    maas_network_interface_physical.bond_nic0[each.key].name,
    maas_network_interface_physical.bond_nic1[each.key].name,
  ]
}

resource "maas_network_interface_vlan" "bond0_3091" {
  for_each = local.nodes_with_bond

  machine = maas_machine.nodes[each.key].id
  name    = "bond0.3091"
  parent  = maas_network_interface_bond.bond0[each.key].name
  vlan    = data.maas_vlan.expanded_vms.id
  fabric  = data.maas_fabric.k8s_prod.id
}

resource "maas_network_interface_vlan" "bond0_3071" {
  for_each = local.nodes_with_bond

  machine = maas_machine.nodes[each.key].id
  name    = "bond0.3071"
  parent  = maas_network_interface_bond.bond0[each.key].name
  vlan    = data.maas_vlan.expanded_hosts.id
  fabric  = data.maas_fabric.k8s_prod.id
}

# Bridge on top of the untagged-workload VLAN - no IP, matches "Unconfigured"
# on the reference node (pod/workload networking manages this itself).
resource "maas_network_interface_bridge" "bond0_br3091" {
  for_each = local.nodes_with_bond

  machine = maas_machine.nodes[each.key].id
  name    = "bond0-br3091"
  parent  = maas_network_interface_vlan.bond0_3091[each.key].id
}

resource "maas_network_interface_link" "mgmt_ip" {
  for_each = var.nodes

  machine           = maas_machine.nodes[each.key].id
  network_interface = maas_network_interface_physical.mgmt[each.key].id
  subnet            = data.maas_subnet.gpu_mgmt.id
  mode              = "STATIC"
  ip_address        = each.value.mgmt_ip_address
  # MAAS rejects default_gateway=true on a subnet with no gateway_ip set -
  # the k8s-gpu-mgmt subnet doesn't have one configured, so derive this
  # from the subnet itself instead of assuming true.
  default_gateway = data.maas_subnet.gpu_mgmt.gateway_ip != ""
}

resource "maas_network_interface_link" "expanded_hosts_ip" {
  for_each = local.nodes_with_bond

  machine           = maas_machine.nodes[each.key].id
  network_interface = maas_network_interface_vlan.bond0_3071[each.key].id
  subnet            = data.maas_subnet.expanded_hosts.id
  # AUTO picks a free IP from the subnet when cluster_ip_address isn't pinned.
  mode       = each.value.cluster_ip_address != null ? "STATIC" : "AUTO"
  ip_address = each.value.cluster_ip_address
}
