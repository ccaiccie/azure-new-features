locals {
  create_vwan           = var.enable_virtual_wan
  create_hub            = var.enable_virtual_wan && var.enable_hub
  create_spoke          = local.create_hub && var.enable_spoke_connection
  create_custom_rt      = local.create_hub && var.enable_custom_route_table && !var.enable_routing_intent
  create_routing_intent = local.create_hub && var.enable_routing_intent && !var.enable_custom_route_table
}

# 1. Resource Group (not created under default flags)
resource "azurerm_resource_group" "this" {
  count    = local.create_vwan ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# 2. Virtual WAN container resource
resource "azurerm_virtual_wan" "this" {
  count                          = local.create_vwan ? 1 : 0
  name                           = var.virtual_wan_name
  resource_group_name            = azurerm_resource_group.this[0].name
  location                       = azurerm_resource_group.this[0].location
  type                           = var.virtual_wan_type
  allow_branch_to_branch_traffic = true
  tags                           = var.tags
}

# 3. Regional Virtual Hub (BILLABLE hourly once created, even with no gateways)
resource "azurerm_virtual_hub" "this" {
  count                                  = local.create_hub ? 1 : 0
  name                                   = var.virtual_hub_name
  resource_group_name                    = azurerm_resource_group.this[0].name
  location                               = azurerm_resource_group.this[0].location
  virtual_wan_id                         = azurerm_virtual_wan.this[0].id
  sku                                    = var.virtual_wan_type
  address_prefix                         = var.virtual_hub_address_prefix
  hub_routing_preference                 = var.hub_routing_preference
  virtual_router_auto_scale_min_capacity = 2
  tags                                   = var.tags
}

# 4. Sample Spoke Virtual Network
resource "azurerm_virtual_network" "spoke" {
  count               = local.create_spoke ? 1 : 0
  name                = var.spoke_vnet_name
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  address_space       = var.spoke_vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "spoke_workload" {
  count                = local.create_spoke ? 1 : 0
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.this[0].name
  virtual_network_name = azurerm_virtual_network.spoke[0].name
  address_prefixes     = [var.spoke_subnet_address_prefix]
}

# 5. Custom Virtual Hub Route Table (mutually exclusive with Routing Intent)
resource "azurerm_virtual_hub_route_table" "isolated" {
  count          = local.create_custom_rt ? 1 : 0
  name           = "rt-isolated-spokes"
  virtual_hub_id = azurerm_virtual_hub.this[0].id
  labels         = ["isolated-spokes"]
}

# 6. Hub Virtual Network Connection (attaches spoke VNet to the Virtual Hub)
resource "azurerm_virtual_hub_connection" "spoke" {
  count                     = local.create_spoke ? 1 : 0
  name                      = "conn-spoke-app"
  virtual_hub_id            = azurerm_virtual_hub.this[0].id
  remote_virtual_network_id = azurerm_virtual_network.spoke[0].id
  internet_security_enabled = local.create_routing_intent

  routing {
    associated_route_table_id = local.create_custom_rt ? azurerm_virtual_hub_route_table.isolated[0].id : azurerm_virtual_hub.this[0].default_route_table_id

    propagated_route_table {
      labels = local.create_custom_rt ? ["default"] : ["default"]
      route_table_ids = [
        azurerm_virtual_hub.this[0].default_route_table_id
      ]
    }
  }
}

# 7. Routing Intent (flagged off by default; requires an Azure Firewall AZFW_Hub
#    or eligible NVA/SaaS next hop in the hub, and NO custom route tables).
#
# To deploy Azure Firewall inside the hub (requires hub address_prefix >= /22
# and incurs continuous Azure Firewall + Secured Virtual Hub hourly charges):
#
# resource "azurerm_firewall" "hub" {
#   name                = "afw-vhub-eastus"
#   location            = azurerm_resource_group.this[0].location
#   resource_group_name = azurerm_resource_group.this[0].name
#   sku_name            = "AZFW_Hub"
#   sku_tier            = "Standard"
#
#   virtual_hub {
#     virtual_hub_id  = azurerm_virtual_hub.this[0].id
#     public_ip_count = 1
#   }
# }
#
resource "azurerm_virtual_hub_routing_intent" "this" {
  count          = local.create_routing_intent ? 1 : 0
  name           = "ri-hub-policies"
  virtual_hub_id = azurerm_virtual_hub.this[0].id

  routing_policy {
    name         = "InternetTrafficPolicy"
    destinations = ["Internet"]
    next_hop     = var.routing_intent_next_hop_id
  }

  routing_policy {
    name         = "PrivateTrafficPolicy"
    destinations = ["PrivateTraffic"]
    next_hop     = var.routing_intent_next_hop_id
  }

  lifecycle {
    precondition {
      condition     = var.routing_intent_next_hop_id != null && trimspace(var.routing_intent_next_hop_id) != ""
      error_message = "routing_intent_next_hop_id must be set to an Azure Firewall (AZFW_Hub) or eligible hub NVA resource ID when enable_routing_intent = true."
    }
  }
}
