locals {
  create_base     = var.enable_network_base
  create_storage  = var.enable_network_base && var.enable_storage_target
  create_dns_zone = var.enable_network_base && var.enable_private_dns_zone
  create_pe       = local.create_storage && var.enable_private_endpoint
  attach_zg       = local.create_pe && local.create_dns_zone && var.enable_dns_zone_group
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_base ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_base ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "private_endpoints" {
  count                             = local.create_base ? 1 : 0
  name                              = var.pe_subnet_name
  resource_group_name               = azurerm_resource_group.lab[0].name
  virtual_network_name              = azurerm_virtual_network.lab[0].name
  address_prefixes                  = [var.pe_subnet_prefix]
  private_endpoint_network_policies = "Enabled"
}

resource "azurerm_storage_account" "target" {
  count                         = local.create_storage ? 1 : 0
  name                          = var.storage_account_name
  resource_group_name           = azurerm_resource_group.lab[0].name
  location                      = azurerm_resource_group.lab[0].location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  public_network_access_enabled = false
  tags                          = var.tags
}

resource "azurerm_private_dns_zone" "blob" {
  count               = local.create_dns_zone ? 1 : 0
  name                = var.private_dns_zone_name
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob_link" {
  count                 = local.create_dns_zone ? 1 : 0
  name                  = "link-${var.vnet_name}"
  resource_group_name   = azurerm_resource_group.lab[0].name
  private_dns_zone_name = azurerm_private_dns_zone.blob[0].name
  virtual_network_id    = azurerm_virtual_network.lab[0].id
  registration_enabled  = false
  tags                  = var.tags
}

resource "azurerm_private_endpoint" "blob" {
  count               = local.create_pe ? 1 : 0
  name                = var.private_endpoint_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  subnet_id           = azurerm_subnet.private_endpoints[0].id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.private_endpoint_name}"
    private_connection_resource_id = azurerm_storage_account.target[0].id
    subresource_names              = ["blob"]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = local.attach_zg ? [1] : []
    content {
      name                 = var.dns_zone_group_name
      private_dns_zone_ids = [azurerm_private_dns_zone.blob[0].id]
    }
  }
}
