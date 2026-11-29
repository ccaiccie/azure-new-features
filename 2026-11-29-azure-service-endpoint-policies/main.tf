locals {
  policy_service_resources = compact(concat(
    var.enable_storage_account ? [azurerm_storage_account.allowed[0].id] : [],
    var.extra_allowed_service_resources
  ))

  attach_policy = var.enable_service_endpoint_policy && length(local.policy_service_resources) > 0
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = var.vnet_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_network_security_group" "app" {
  name                = "nsg-sep-app"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-Storage-All"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "Storage"
  }

  security_rule {
    name                       = "Deny-Internet-All"
    priority                   = 110
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "Internet"
  }
}

resource "azurerm_storage_account" "allowed" {
  count = var.enable_storage_account ? 1 : 0

  name                            = var.allowed_storage_account_name
  resource_group_name             = azurerm_resource_group.lab.name
  location                        = azurerm_resource_group.lab.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = var.tags
}

resource "azurerm_storage_account" "denied" {
  count = var.enable_storage_account ? 1 : 0

  name                            = var.denied_storage_account_name
  resource_group_name             = azurerm_resource_group.lab.name
  location                        = azurerm_resource_group.lab.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  account_kind                    = "StorageV2"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = var.tags
}

resource "azurerm_subnet_service_endpoint_storage_policy" "lab" {
  count = local.attach_policy ? 1 : 0

  name                = "sep-storage-allowlist"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  tags                = var.tags

  definition {
    name              = "allow-approved-storage"
    description       = "Allow egress over Microsoft.Storage service endpoint only to approved storage accounts."
    service           = "Microsoft.Storage"
    service_resources = local.policy_service_resources
  }
}

resource "azurerm_subnet" "app" {
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = var.subnet_address_prefixes

  # Prerequisite: Microsoft.Storage service endpoint must be enabled on the subnet
  service_endpoints = ["Microsoft.Storage"]

  # Attach the service endpoint policy only when explicitly enabled
  service_endpoint_policy_ids = local.attach_policy ? [
    azurerm_subnet_service_endpoint_storage_policy.lab[0].id
  ] : []
}

resource "azurerm_subnet_network_security_group_association" "app" {
  subnet_id                 = azurerm_subnet.app.id
  network_security_group_id = azurerm_network_security_group.app.id
}

resource "azurerm_storage_account_network_rules" "allowed" {
  count = var.enable_storage_account ? 1 : 0

  storage_account_id         = azurerm_storage_account.allowed[0].id
  default_action             = "Deny"
  virtual_network_subnet_ids = [azurerm_subnet.app.id]
}

resource "azurerm_storage_account_network_rules" "denied" {
  count = var.enable_storage_account ? 1 : 0

  storage_account_id         = azurerm_storage_account.denied[0].id
  default_action             = "Deny"
  virtual_network_subnet_ids = [azurerm_subnet.app.id]
}
