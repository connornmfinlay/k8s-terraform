# MAAS instance: k8s-maas
# (see managededge inventories/managed_edge/host_vars/k8s-maas/maas.yml)
# maas_url = "http://REDACTED_IP:5240/MAAS"
# Set maas_url, maas_api_key, bios_user, bios_pass, admin_* in secrets.tfvars (gitignored) - see README.
#
# Network layout for each node (see network_interfaces.tf): 1G NIC is the
# PXE + static mgmt IP NIC (REDACTED_IP/23, k8s-gpu-mgmt fabric); two
# 100G NICs are bonded into bond0 (k8s-prod fabric), which carries
# bond0.3091 "k8s-expanded-vms" (bridged, no IP) and bond0.3071
# "k8s-expanded-hosts" (static IP, REDACTED_IP/23 - cluster_ip_address
# mirrors the mgmt IP's last octet, but in 10.22.25.x rather than 10.21.25.x).
#
# All nodes below go into the "k8s" MAAS resource pool (that's now also the
# variable's default in variables.tf, since this repo is k8s-maas-only).
#
# Storage per node (see raid.tf): boot_disk is the 480GB sda; the four
# 1920GB NVMe drives (nvme0n1-nvme3n1) go into nvme_disks and get combined
# into one RAID10 array, mounted at var.nvme_raid_mount_point (default /mnt).
#
# k8s-tgpu01-05: mgmt MAC/IP from managededge
# inventories/k8s/host_vars/k8s-tgpuNN/networks.yml; bios_address (BMC),
# bond NIC MACs, and disk id_path/size all pulled directly from MAAS/ilorest
# on k8s-maas (2025-09 - see chat: `ilorest list --selector EthernetInterface`
# for NICs/BMC, `maas admin machine read <system_id>` for blockdevice_set
# after commissioning). bios_address follows this repo's mgmt 10.21.x.y <->
# BMC 10.20.x.y convention, confirmed directly for all 5 via ilorest.
#
nodes = {
  k8s-tgpu01 = {
    bios_address  = "REDACTED_IP"
    hostname      = "k8s-tgpu01"
    pool          = "k8s"
    distro_series = "custom/rocky9"

    mgmt_mac_address = "REDACTED_MAC"
    mgmt_ip_address  = "REDACTED_IP"

    bond_nic0_mac_address = "REDACTED_MAC"
    bond_nic1_mac_address = "REDACTED_MAC"
    cluster_ip_address    = "REDACTED_IP"

    boot_disk = {
      name           = "sda"
      id_path        = "/dev/disk/by-id/wwn-REDACTED_WWN"
      size_gigabytes = 480
    }

    nvme_disks = {
      nvme0n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme1n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme2n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme3n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
    }
  }

  k8s-tgpu02 = {
    bios_address  = "REDACTED_IP"
    hostname      = "k8s-tgpu02"
    pool          = "k8s"
    distro_series = "custom/rocky9"

    mgmt_mac_address = "REDACTED_MAC"
    mgmt_ip_address  = "REDACTED_IP"

    bond_nic0_mac_address = "REDACTED_MAC"
    bond_nic1_mac_address = "REDACTED_MAC"
    cluster_ip_address    = "REDACTED_IP"

    boot_disk = {
      name           = "sda"
      id_path        = "/dev/disk/by-id/wwn-REDACTED_WWN"
      size_gigabytes = 480
    }

    nvme_disks = {
      nvme0n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme1n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme2n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme3n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
    }
  }

  k8s-tgpu03 = {
    bios_address  = "REDACTED_IP"
    hostname      = "k8s-tgpu03"
    pool          = "k8s"
    distro_series = "custom/rocky9"

    mgmt_mac_address = "REDACTED_MAC"
    mgmt_ip_address  = "REDACTED_IP"

    bond_nic0_mac_address = "REDACTED_MAC"
    bond_nic1_mac_address = "REDACTED_MAC" # second 100G NIC, swapped 2026-09
    cluster_ip_address    = "REDACTED_IP"

    boot_disk = {
      name           = "sda"
      id_path        = "/dev/disk/by-id/wwn-REDACTED_WWN"
      size_gigabytes = 480
    }

    nvme_disks = {
      nvme0n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme1n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme2n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme3n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
    }
  }

  k8s-tgpu04 = {
    bios_address  = "REDACTED_IP"
    hostname      = "k8s-tgpu04"
    pool          = "k8s"
    distro_series = "custom/rocky9"

    mgmt_mac_address = "REDACTED_MAC"
    mgmt_ip_address  = "REDACTED_IP"

    bond_nic0_mac_address = "REDACTED_MAC"
    bond_nic1_mac_address = "REDACTED_MAC"
    cluster_ip_address    = "REDACTED_IP"

    boot_disk = {
      name           = "sda"
      id_path        = "/dev/disk/by-id/wwn-REDACTED_WWN"
      size_gigabytes = 480
    }

    nvme_disks = {
      nvme0n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme1n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme2n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme3n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
    }
  }

  k8s-tgpu05 = {
    bios_address  = "REDACTED_IP"
    hostname      = "k8s-tgpu05"
    pool          = "k8s"
    distro_series = "custom/rocky9"

    mgmt_mac_address = "REDACTED_MAC"
    mgmt_ip_address  = "REDACTED_IP"

    bond_nic0_mac_address = "REDACTED_MAC"
    bond_nic1_mac_address = "REDACTED_MAC"
    cluster_ip_address    = "REDACTED_IP"

    boot_disk = {
      name           = "sda"
      id_path        = "/dev/disk/by-id/wwn-REDACTED_WWN"
      size_gigabytes = 480
    }

    nvme_disks = {
      nvme0n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme1n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme2n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
      nvme3n1 = { id_path = "/dev/disk/by-id/nvme-eui.REDACTED_EUI", size_gigabytes = 1920 }
    }
  }
}
