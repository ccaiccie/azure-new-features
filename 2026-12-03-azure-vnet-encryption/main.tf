locals {
  create_primary = var.enable_lab
  create_peering = var.enable_lab && var.enable_peered_vnet
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_primary ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "primary" {
  count               = local.create_primary ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags

  encryption {
    enforcement = var.encryption_enforcement
  }
}

resource "azurerm_subnet" "primary_workloads" {
  count                = local.create_primary ? 1 : 0
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.primary[0].name
  address_prefixes     = var.subnet_address_prefixes
}

resource "azurerm_virtual_network" "peer" {
  count               = local.create_peering ? 1 : 0
  name                = var.peered_vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.peered_vnet_address_space
  tags                = var.tags

  encryption {
    enforcement = var.encryption_enforcement
  }
}

resource "azurerm_subnet" "peer_workloads" {
  count                = local.create_peering ? 1 : 0
  name                 = "snet-peer-workloads"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.peer[0].name
  address_prefixes     = var.peered_subnet_address_prefixes
}

resource "azurerm_virtual_network_peering" "primary_to_peer" {
  count                        = local.create_peering ? 1 : 0
  name                         = "peer-primary-to-peer"
  resource_group_name          = azurerm_resource_group.lab[0].name
  virtual_network_name         = azurerm_virtual_network.primary[0].name
  remote_virtual_network_id    = azurerm_virtual_network.peer[0].id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
}

resource "azurerm_virtual_network_peering" "peer_to_primary" {
  count                        = local.create_peering ? 1 : 0
  name                         = "peer-peer-to-primary"
  resource_group_name          = azurerm_resource_group.lab[0].name
  virtual_network_name         = azurerm_virtual_network.peer[0].name
  remote_virtual_network_id    = azurerm_virtual_network.primary[0].id
  allow_virtual_network_access = true
  allow_forwarded_traffic      = false
}
