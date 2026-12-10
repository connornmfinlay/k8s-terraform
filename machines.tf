resource "maas_machine" "nodes" {
  for_each = var.nodes

  hostname        = each.value.hostname
  pxe_mac_address = each.value.mgmt_mac_address # 1G mgmt NIC, PXE-enabled
  architecture    = each.value.architecture
  domain          = each.value.domain
  zone            = each.value.zone
  pool            = each.value.pool
  power_type      = "ipmi"
  power_parameters = jsonencode({
    power_driver    = "LAN_2_0"
    power_boot_type = "efi"
    power_address   = each.value.bios_address # ILO address
    power_user      = var.bios_user
    power_pass      = var.bios_pass

    # Use administrative credentials appropriate for the management controller.
    privilege_level = "ADMIN"
  })
  timeouts {
    create = "90m"
  }
}
