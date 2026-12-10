resource "maas_block_device" "boot" {
  for_each = var.nodes

  machine        = maas_machine.nodes[each.key].id
  name           = each.value.boot_disk.name
  id_path        = each.value.boot_disk.id_path
  size_gigabytes = each.value.boot_disk.size_gigabytes
  is_boot_device = true

  partitions {
    size_gigabytes = 1
    fs_type        = "fat32"
    mount_point    = "/boot/efi"
  }

  partitions {
    size_gigabytes = each.value.boot_disk.size_gigabytes - 3
    fs_type        = "ext4"
    mount_point    = "/"
  }
}

locals {
  data_disks = merge([
    for node_key, node in var.nodes : {
      for disk_key, disk in node.data_disks :
      "${node_key}:${disk_key}" => {
        node_key       = node_key
        name           = disk.name
        id_path        = disk.id_path
        size_gigabytes = disk.size_gigabytes
        fs_type        = disk.fs_type
        mount_point    = disk.mount_point
      }
    }
  ]...)
}

resource "maas_block_device" "data" {
  for_each = local.data_disks

  machine        = maas_machine.nodes[each.value.node_key].id
  name           = each.value.name
  id_path        = each.value.id_path
  size_gigabytes = each.value.size_gigabytes

  partitions {
    size_gigabytes = each.value.size_gigabytes - 2
    fs_type        = each.value.fs_type
    mount_point    = each.value.mount_point
  }
}
