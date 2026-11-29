# ==============================================================================
# Azure Virtual Network Manager - Routing Configurations Safe-by-Default Lab
# Official azurerm provider resources (Microsoft.Network API 2025-07-01)
# ==============================================================================

locals {
  create_network               = var.enable_network
  create_network_manager       = var.enable_network && var.enable_network_manager
  create_routing_configuration = local.create_network_manager && var.enable_routing_configuration
  create_deployment            = local.create_routing_configuration && var.enable_deploy
}

data "azurerm_subscription" "current" {
  count = local.create_network_manager ? 1 : 0
}

# 1. Resource Group and Two Sample Spoke VNets
resource "azurerm_resource_group" "lab" {
  count    = local.create_network ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "spoke_001" {
  count               = local.create_network ? 1 : 0
  name                = "vnet-001"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.1.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "spoke_001_default" {
  count                = local.create_network ? 1 : 0
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.spoke_001[0].name
  address_prefixes     = ["10.1.0.0/24"]
}

resource "azurerm_virtual_network" "spoke_002" {
  count               = local.create_network ? 1 : 0
  name                = "vnet-002"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.2.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "spoke_002_default" {
  count                = local.create_network ? 1 : 0
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.spoke_002[0].name
  address_prefixes     = ["10.2.0.0/24"]
}

# 2. Azure Virtual Network Manager (Routing scope access) + Network Group
resource "azurerm_network_manager" "lab" {
  count               = local.create_network_manager ? 1 : 0
  name                = var.network_manager_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  scope {
    subscription_ids = [data.azurerm_subscription.current[0].id]
  }

  scope_accesses = ["Routing"]
  description    = "Safe-by-default lab Network Manager for centralized UDR routing configurations"
  tags           = var.tags
}

resource "azurerm_network_manager_network_group" "spokes" {
  count              = local.create_network_manager ? 1 : 0
  name               = var.network_group_name
  network_manager_id = azurerm_network_manager.lab[0].id
  member_type        = "VirtualNetwork"
  description        = "Target network group containing sample spoke VNets"
}

resource "azurerm_network_manager_static_member" "spoke_001" {
  count                     = local.create_network_manager ? 1 : 0
  name                      = "sm-vnet-001"
  network_group_id          = azurerm_network_manager_network_group.spokes[0].id
  target_virtual_network_id = azurerm_virtual_network.spoke_001[0].id
}

resource "azurerm_network_manager_static_member" "spoke_002" {
  count                     = local.create_network_manager ? 1 : 0
  name                      = "sm-vnet-002"
  network_group_id          = azurerm_network_manager_network_group.spokes[0].id
  target_virtual_network_id = azurerm_virtual_network.spoke_002[0].id
}

# 3. Routing Configuration, Rule Collection, and Routing Rule
resource "azurerm_network_manager_routing_configuration" "lab" {
  count                  = local.create_routing_configuration ? 1 : 0
  name                   = var.routing_configuration_name
  network_manager_id     = azurerm_network_manager.lab[0].id
  route_table_usage_mode = var.route_table_usage_mode
  description            = "Centralized UDR routing configuration for spoke network group"
}

resource "azurerm_network_manager_routing_rule_collection" "spokes" {
  count                         = local.create_routing_configuration ? 1 : 0
  name                          = var.rule_collection_name
  routing_configuration_id      = azurerm_network_manager_routing_configuration.lab[0].id
  network_group_ids             = [azurerm_network_manager_network_group.spokes[0].id]
  bgp_route_propagation_enabled = var.bgp_route_propagation_enabled
  description                   = "Rule collection targeting the spoke network group"
}

resource "azurerm_network_manager_routing_rule" "default_route" {
  count              = local.create_routing_configuration ? 1 : 0
  name               = var.routing_rule_name
  rule_collection_id = azurerm_network_manager_routing_rule_collection.spokes[0].id
  description        = "Route rule directing target traffic to the configured next hop"

  destination {
    type    = var.destination_type
    address = var.destination_address
  }

  next_hop {
    type    = var.next_hop_type
    address = var.next_hop_type == "VirtualAppliance" ? var.next_hop_address : null
  }
}

# 4. Explicit Routing Deployment (disabled by default!)
# Creating a routing configuration creates ZERO routes until committed/deployed.
resource "azurerm_network_manager_deployment" "routing" {
  count              = local.create_deployment ? 1 : 0
  network_manager_id = azurerm_network_manager.lab[0].id
  location           = var.location
  scope_access       = "Routing"
  configuration_ids  = [azurerm_network_manager_routing_configuration.lab[0].id]

  triggers = {
    rule_id               = azurerm_network_manager_routing_rule.default_route[0].id
    route_table_usage     = var.route_table_usage_mode
    bgp_propagation       = tostring(var.bgp_route_propagation_enabled)
    destination_signature = "${var.destination_type}:${var.destination_address}"
    next_hop_signature    = "${var.next_hop_type}:${var.next_hop_type == "VirtualAppliance" ? var.next_hop_address : "none"}"
  }

  depends_on = [
    azurerm_network_manager_static_member.spoke_001,
    azurerm_network_manager_static_member.spoke_002,
    azurerm_network_manager_routing_rule.default_route
  ]
}
