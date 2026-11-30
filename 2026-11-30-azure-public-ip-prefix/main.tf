locals {
  create_rg     = var.enable_resource_group
  create_prefix = var.enable_resource_group && var.enable_public_ip_prefix
  create_pip    = local.create_prefix && var.enable_derived_public_ip
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_public_ip_prefix" "lab" {
  count               = local.create_prefix ? 1 : 0
  name                = var.prefix_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "Standard"
  ip_version          = var.ip_version
  prefix_length       = var.prefix_length
  zones               = var.zones
  tags                = var.tags
}

resource "azurerm_public_ip" "derived" {
  count               = local.create_pip ? 1 : 0
  name                = var.derived_public_ip_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  ip_version          = var.ip_version
  zones               = var.zones
  public_ip_prefix_id = azurerm_public_ip_prefix.lab[0].id
  tags                = var.tags
}
