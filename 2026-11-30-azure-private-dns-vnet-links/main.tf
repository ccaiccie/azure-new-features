locals {
  create_rg       = var.enable_network_base
  create_zone     = var.enable_network_base && var.enable_private_dns_zone
  create_reg_link = local.create_zone && var.enable_registration_link
  create_res_link = local.create_zone && var.enable_resolution_link
  create_a_record = local.create_zone && var.enable_sample_a_record
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "registration" {
  count               = local.create_rg ? 1 : 0
  name                = var.registration_vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = [var.registration_vnet_cidr]
  tags                = var.tags
}

resource "azurerm_virtual_network" "resolution" {
  count               = local.create_rg ? 1 : 0
  name                = var.resolution_vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = [var.resolution_vnet_cidr]
  tags                = var.tags
}

resource "azurerm_private_dns_zone" "lab" {
  count               = local.create_zone ? 1 : 0
  name                = var.private_dns_zone_name
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "registration" {
  count                = local.create_reg_link ? 1 : 0
  name                 = "link-registration-vnet"
  private_dns_zone_id  = azurerm_private_dns_zone.lab[0].id
  virtual_network_id   = azurerm_virtual_network.registration[0].id
  registration_enabled = true
  resolution_policy    = "Default"
  tags                 = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "resolution" {
  count                = local.create_res_link ? 1 : 0
  name                 = "link-resolution-vnet"
  private_dns_zone_id  = azurerm_private_dns_zone.lab[0].id
  virtual_network_id   = azurerm_virtual_network.resolution[0].id
  registration_enabled = false
  resolution_policy    = var.resolution_link_policy
  tags                 = var.tags
}

resource "azurerm_private_dns_a_record" "sample" {
  count               = local.create_a_record ? 1 : 0
  name                = "app01"
  private_dns_zone_id = azurerm_private_dns_zone.lab[0].id
  ttl                 = 300
  records             = ["10.40.1.10"]
  tags                = var.tags
}
