# Safe-by-default Azure Private Link lab skeleton.
# With default variables (all enable_* flags = false), `terraform plan` and `terraform apply`
# create ZERO Azure resources and ZERO billable private endpoints or Private DNS zones.

locals {
  create_foundation = var.enable_foundation
  create_storage    = var.enable_foundation && var.enable_storage_account
  create_dns        = var.enable_foundation && var.enable_private_dns_zone
  create_pe         = local.create_storage && var.enable_private_endpoint
}

resource "random_string" "storage_suffix" {
  count   = local.create_storage ? 1 : 0
  length  = 6
  upper   = false
  special = false
}

# 1. Foundation: Resource Group, Consumer VNet, and Private Endpoint Subnet
resource "azurerm_resource_group" "lab" {
  count    = local.create_foundation ? 1 : 0
  name     = "rg-${var.name_prefix}-privatelink"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_foundation ? 1 : 0
  name                = "vnet-${var.name_prefix}-consumer"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "endpoints" {
  count                             = local.create_foundation ? 1 : 0
  name                              = "snet-endpoints"
  resource_group_name               = azurerm_resource_group.lab[0].name
  virtual_network_name              = azurerm_virtual_network.lab[0].name
  address_prefixes                  = var.endpoint_subnet_prefix
  private_endpoint_network_policies = var.pe_network_policies
}

# 2. Target PaaS Resource Skeleton: GPv2 Azure Storage Account
resource "azurerm_storage_account" "lab" {
  count                         = local.create_storage ? 1 : 0
  name                          = "${var.name_prefix}st${random_string.storage_suffix[0].result}"
  resource_group_name           = azurerm_resource_group.lab[0].name
  location                      = azurerm_resource_group.lab[0].location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  account_kind                  = "StorageV2"
  min_tls_version               = "TLS1_2"
  public_network_access_enabled = var.storage_public_access_enabled
  tags                          = var.tags
}

# 3. Private DNS Zone & Virtual Network Link (Official Commercial Cloud Blob Zone)
resource "azurerm_private_dns_zone" "blob" {
  count               = local.create_dns ? 1 : 0
  name                = "privatelink.blob.core.windows.net"
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "blob" {
  count                 = local.create_dns ? 1 : 0
  name                  = "vnet-link-blob"
  resource_group_name   = azurerm_resource_group.lab[0].name
  private_dns_zone_name = azurerm_private_dns_zone.blob[0].name
  virtual_network_id    = azurerm_virtual_network.lab[0].id
  registration_enabled  = false
  tags                  = var.tags
}

# 4. Private Endpoint Skeleton with Optional Automated Private DNS Zone Group
resource "azurerm_private_endpoint" "storage_blob" {
  count               = local.create_pe ? 1 : 0
  name                = "pe-${var.name_prefix}-storage-blob"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  subnet_id           = azurerm_subnet.endpoints[0].id
  tags                = var.tags

  private_service_connection {
    name                           = "psc-${var.name_prefix}-storage-blob"
    private_connection_resource_id = azurerm_storage_account.lab[0].id
    subresource_names              = ["blob"]
    is_manual_connection           = var.is_manual_connection
    request_message                = var.is_manual_connection ? "Lab manual approval request for blob private endpoint" : null
  }

  dynamic "private_dns_zone_group" {
    for_each = local.create_dns ? [1] : []
    content {
      name                 = "dns-zone-group-blob"
      private_dns_zone_ids = [azurerm_private_dns_zone.blob[0].id]
    }
  }
}
