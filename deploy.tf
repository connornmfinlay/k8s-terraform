resource "maas_instance" "nodes" {
  # Only deploy nodes whose bonded cluster networking is actually in place
  # (see local.nodes_with_bond in network_interfaces.tf) - a node still
  # missing its second 100G NIC MAC stays commissioned-but-undeployed rather
  # than getting an OS with only mgmt networking configured.
  for_each = local.nodes_with_bond

  allocate_params {
    hostname = each.value.hostname
  }

  deploy_params {
    distro_series = each.value.distro_series
    user_data = templatefile("${path.module}/cloud-init/user-data.yml.tpl", {
      admin_account  = var.admin_account
      admin_password = var.admin_password
      admin_ssh_key  = trimspace(var.admin_ssh_public_key)
    })
  }

  # Network config is managed entirely by the standalone interface resources
  # in network_interfaces.tf (physical/bond/vlan/bridge/link) - the provider
  # does not allow mixing those with an in-line `network_interfaces` block
  # here, so it's intentionally omitted.
  depends_on = [
    maas_block_device.boot,
    maas_block_device.data,
    maas_block_device.nvme,
    maas_raid.nvme_raid10,
    maas_network_interface_physical.mgmt,
    maas_network_interface_physical.bond_nic0,
    maas_network_interface_physical.bond_nic1,
    maas_network_interface_bond.bond0,
    maas_network_interface_vlan.bond0_3091,
    maas_network_interface_vlan.bond0_3071,
    maas_network_interface_bridge.bond0_br3091,
    maas_network_interface_link.mgmt_ip,
    maas_network_interface_link.expanded_hosts_ip,
  ]

  timeouts {
    create = "60m"
    delete = "30m"
  }
}
