# NVMe RAID10 array, built from each node's nvme_disks (see variables.tf).
# RAID members must be bare, unpartitioned block devices - the RAID itself
# gets the filesystem/mount point, not its member disks.

locals {
  nvme_disks = merge([
    for node_key, node in var.nodes : {
      for disk_key, disk in node.nvme_disks :
      "${node_key}:${disk_key}" => {
        node_key       = node_key
        name           = disk_key
        id_path        = disk.id_path
        size_gigabytes = disk.size_gigabytes
      }
    }
  ]...)

  # Node keys that actually have NVMe disks to RAID.
  nvme_raid_nodes = {
    for node_key, node in var.nodes : node_key => [
      for disk_key, _ in node.nvme_disks : "${node_key}:${disk_key}"
    ] if length(node.nvme_disks) > 0
  }
}

resource "maas_block_device" "nvme" {
  for_each = local.nvme_disks

  machine        = maas_machine.nodes[each.value.node_key].id
  name           = each.value.name
  id_path        = each.value.id_path
  size_gigabytes = each.value.size_gigabytes
  tags           = ["ssd"]
}

resource "maas_raid" "nvme_raid10" {
  for_each = local.nvme_raid_nodes

  machine     = maas_machine.nodes[each.key].id
  name        = "md0"
  level       = "10"
  fs_type     = "ext4"
  mount_point = var.nvme_raid_mount_point

  block_devices = [for disk_id in each.value : maas_block_device.nvme[disk_id].id]
}
