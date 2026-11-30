data "azurerm_subscription" "current" {
  count = var.enable_network_manager ? 1 : 0
}

resource "azurerm_resource_group" "lab" {
  count    = var.enable_network_manager ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_network_manager" "lab" {
  count               = var.enable_network_manager ? 1 : 0
  name                = var.network_manager_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  description         = "Safe-by-default Azure Virtual Network Manager IPAM lab"

  scope {
    subscription_ids = [data.azurerm_subscription.current[0].id]
  }
}

resource "azurerm_network_manager_ipam_pool" "root" {
  count              = var.enable_network_manager && var.enable_ipam_pool ? 1 : 0
  name               = var.root_pool_name
  location           = azurerm_resource_group.lab[0].location
  network_manager_id = azurerm_network_manager.lab[0].id
  display_name       = "Global-Root-IPAM-Pool"
  description        = "Top-level planned address space"
  address_prefixes   = var.root_pool_prefixes
}

resource "azurerm_network_manager_ipam_pool" "child" {
  count              = var.enable_network_manager && var.enable_ipam_pool && var.enable_child_pool ? 1 : 0
  name               = var.child_pool_name
  location           = azurerm_resource_group.lab[0].location
  network_manager_id = azurerm_network_manager.lab[0].id
  parent_pool_name   = azurerm_network_manager_ipam_pool.root[0].name
  display_name       = "Prod-West-Child-Pool"
  description        = "Child pool carved from the root pool"
  address_prefixes   = var.child_pool_prefixes
}

resource "azurerm_network_manager_ipam_pool_static_cidr" "reserved" {
  count            = var.enable_network_manager && var.enable_ipam_pool && var.enable_static_cidr ? 1 : 0
  name             = var.static_cidr_name
  ipam_pool_id     = azurerm_network_manager_ipam_pool.root[0].id
  address_prefixes = var.static_cidr_prefixes
}

# Optional VNet association: creates a VNet with zero NICs so no billable active IPs exist.
# Uses child pool if enabled, otherwise draws from the root pool.
resource "azurerm_virtual_network" "demo" {
  count               = var.enable_network_manager && var.enable_ipam_pool && var.enable_vnet_association ? 1 : 0
  name                = var.vnet_name
  location            = var.vnet_location
  resource_group_name = azurerm_resource_group.lab[0].name

  ip_address_pool {
    id                     = var.enable_child_pool ? azurerm_network_manager_ipam_pool.child[0].id : azurerm_network_manager_ipam_pool.root[0].id
    number_of_ip_addresses = var.vnet_ip_count
  }
}
