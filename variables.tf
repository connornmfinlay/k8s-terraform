variable "maas_api_key" {
  sensitive = true
}
variable "maas_url" {}
variable "bios_user" {
  sensitive = true
}

variable "bios_pass" {
  sensitive = true
}

variable "admin_account" {
  description = "Hashed admin username"
  sensitive   = true
}

variable "admin_password" {
  description = "Hashed password for admin user"
  sensitive   = true
}

variable "admin_ssh_public_key" {
  description = "SSH public key for admin user"
  type        = string
}

variable "nodes" {
  description = <<-EOT
    Map of K8s nodes to manage, using the bonded-100G + dedicated 1G mgmt
    network layout: a 1G NIC carries PXE boot + a static mgmt IP on the
    "k8s-gpu-mgmt" fabric; two 100G NICs are bonded into bond0 on the
    "k8s-prod" fabric, which carries an untagged native VLAN plus two
    tagged sub-interfaces: bond0.3091 ("k8s-expanded-vms", bridged, no
    IP - left for workload/pod networking) and bond0.3071
    ("k8s-expanded-hosts", AUTO-assigned IP by default, or pin one via
    cluster_ip_address). See network_interfaces.tf.

    Interface names are left unset (null) below so MAAS keeps whatever name
    it auto-discovers on each machine - do not assume the ens<N>f<N>np<N>
    naming from any one reference machine applies to different hardware.
  EOT
  type = map(object({
    hostname      = string
    bios_address  = string # ILO/iDRAC/BMC address
    distro_series = optional(string, "custom/rocky9") # custom/uploaded MAAS boot resource
    domain        = optional(string, "example.org")
    pool          = optional(string, "k8s") # MAAS resource pool
    zone          = optional(string, "default")
    architecture  = optional(string, "amd64/generic")

    # 1G NIC - PXE boot + static mgmt IP (k8s-gpu-mgmt fabric,
    # REDACTED_IP/23).
    mgmt_mac_address = string
    mgmt_ip_address  = string
    mgmt_nic_name    = optional(string) # leave unset to keep MAAS's discovered name

    # bond0 members - 100G NICs, k8s-prod fabric. bond_nic1_mac_address
    # is optional: leave it unset for a node whose second 100G NIC isn't
    # available yet (e.g. awaiting a hardware swap) - the bond, its VLANs/
    # bridge/cluster link, and the OS deploy are all skipped for that node
    # until it's set, without touching anything already created for it
    # (machine, mgmt NIC, storage/RAID). See network_interfaces.tf.
    bond_nic0_mac_address = string
    bond_nic0_name        = optional(string) # leave unset to keep MAAS's discovered name
    bond_nic1_mac_address = optional(string)
    bond_nic1_name        = optional(string) # leave unset to keep MAAS's discovered name

    # bond0.3071 - k8s-expanded-hosts VLAN (REDACTED_IP/23). Leave unset
    # to let MAAS auto-assign a free IP from the subnet; set to pin one.
    cluster_ip_address = optional(string)

    boot_disk = object({
      name           = string
      id_path        = string
      size_gigabytes = number
    })

    data_disks = optional(map(object({
      name           = string
      id_path        = string
      size_gigabytes = number
      fs_type        = optional(string, "ext4")
      mount_point    = string
    })), {})

    # NVMe drives to combine into one RAID10 array (see raid.tf) - registered
    # as bare, unpartitioned block devices; MAAS doesn't allow the boot disk
    # or partitioned block devices as RAID members. Map key is the disk's
    # device name (e.g. nvme0n1).
    nvme_disks = optional(map(object({
      id_path        = string
      size_gigabytes = number
    })), {})
  }))
  default = {}
}

variable "nvme_raid_mount_point" {
  description = "Mount point for each node's NVMe RAID10 array (nvme_disks in the nodes variable). Applies to every node that has nvme_disks set."
  type        = string
  default     = "/mnt"
}
