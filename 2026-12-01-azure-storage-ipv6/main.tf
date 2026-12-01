locals {
  create_rg      = var.enable_resource_group
  create_storage = var.enable_resource_group && var.enable_storage_account
  create_fw      = local.create_storage && var.enable_storage_firewall_rules
}

resource "random_string" "suffix" {
  count   = local.create_storage ? 1 : 0
  length  = 6
  special = false
  upper   = false
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# StorageV2 account prepared for Azure Storage IPv6 public preview testing.
# Per official Microsoft docs:
# - IPv6 public preview requires General-purpose v2 (StorageV2).
# - Internet routing preference is not supported; MicrosoftRouting is required.
# - Do not attach VNet service endpoint rules when testing IPv6 public endpoints.
# - Enabling publishIpv6Endpoint=true is performed via Azure CLI / Portal / REST
#   after registering Microsoft.Storage/AllowPublishingIPv6Endpoints (see cli-walkthrough.sh).
resource "azurerm_storage_account" "lab" {
  count = local.create_storage ? 1 : 0

  name                          = "${var.storage_account_prefix}${random_string.suffix[0].result}"
  resource_group_name           = azurerm_resource_group.lab[0].name
  location                      = azurerm_resource_group.lab[0].location
  account_kind                  = "StorageV2"
  account_tier                  = "Standard"
  account_replication_type      = var.account_replication_type
  min_tls_version               = "TLS1_2"
  https_traffic_only_enabled    = true
  public_network_access_enabled = true

  routing {
    choice = "MicrosoftRouting"
  }

  tags = var.tags
}

# Default-deny storage firewall without virtual_network_subnet_ids.
# Per Microsoft Learn, service endpoints do not currently support IPv6 and
# configuring a VNet rule prevents IPv6 clients from reaching the IPv6 public endpoint.
resource "azurerm_storage_account_network_rules" "lab" {
  count = local.create_fw ? 1 : 0

  storage_account_id = azurerm_storage_account.lab[0].id
  default_action     = "Deny"
  ip_rules           = var.allowed_ip_rules
  bypass             = ["AzureServices"]
}
