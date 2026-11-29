# Safe-by-default Azure Custom IP Address Prefix (BYOIP) lab.
# Both enable_custom_ip_prefix and enable_public_ip_prefix default to false,
# so `terraform plan` / `terraform apply` creates zero billable custom or public
# prefix resources and never attempts to onboard a real customer CIDR.

resource "azurerm_resource_group" "lab" {
  count    = var.create_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_custom_ip_prefix" "unified" {
  count = var.enable_custom_ip_prefix ? 1 : 0

  name                = var.custom_ip_prefix_name
  location            = var.create_resource_group ? azurerm_resource_group.lab[0].location : var.location
  resource_group_name = var.create_resource_group ? azurerm_resource_group.lab[0].name : var.resource_group_name

  cidr                          = var.custom_ip_prefix_cidr
  zones                         = var.zones
  roa_validity_end_date         = var.roa_validity_end_date
  wan_validation_signed_message = var.wan_validation_signed_message
  commissioning_enabled         = var.commissioning_enabled
  internet_advertising_disabled = var.internet_advertising_disabled

  tags = var.tags
}

resource "azurerm_public_ip_prefix" "derived" {
  count = var.enable_custom_ip_prefix && var.enable_public_ip_prefix ? 1 : 0

  name                = var.public_ip_prefix_name
  location            = azurerm_custom_ip_prefix.unified[0].location
  resource_group_name = azurerm_custom_ip_prefix.unified[0].resource_group_name

  sku                 = "Standard"
  ip_version          = "IPv4"
  prefix_length       = var.public_ip_prefix_length
  zones               = var.zones
  custom_ip_prefix_id = azurerm_custom_ip_prefix.unified[0].id

  tags = var.tags
}
