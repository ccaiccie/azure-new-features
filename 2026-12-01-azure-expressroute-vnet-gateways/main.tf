# Safe-by-default Azure ExpressRoute Virtual Network Gateway Lab
#
# COST AND SAFETY WARNING:
# - Every enable_* flag defaults to false so `terraform apply` deploys ZERO billable resources
#   until you explicitly opt in.
# - Do NOT create or resize a production ExpressRoute gateway from this lab.
# - Do NOT attach this lab to a production ExpressRoute circuit or production virtual network.
# - ExpressRoute virtual network gateways and circuits can be expensive and gateway deployment
#   can take 45 minutes or more.

locals {
  create_rg   = var.enable_resource_group
  create_vnet = var.enable_resource_group && var.enable_vnet_and_gateway_subnet
  create_pip  = var.enable_resource_group && var.enable_public_ip
  create_gw   = local.create_vnet && local.create_pip && var.enable_expressroute_gateway

  fastpath_capable_skus = ["UltraPerformance", "ErGw3AZ", "ErGwScale"]
  az_enabled_skus       = ["ErGw1AZ", "ErGw2AZ", "ErGw3AZ", "ErGwScale"]
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_vnet ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# Mandatory exact subnet name: GatewaySubnet
# Official docs: /27 or larger for most configurations; /26 or larger for 16 circuits;
# never attach an NSG or a 0.0.0.0/0 UDR to GatewaySubnet.
resource "azurerm_subnet" "gateway" {
  count                = local.create_vnet ? 1 : 0
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = var.gateway_subnet_prefixes
}

resource "azurerm_subnet" "workload" {
  count                = local.create_vnet ? 1 : 0
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.workload_subnet_prefix]
}

# Official docs: Basic SKU public IPs are retired and not supported for ExpressRoute gateways.
# Use Standard SKU with Static allocation. (In the Azure portal and PowerShell/CLI, Microsoft
# also supports auto-assigned Standard Public IPs for standard gateways.)
resource "azurerm_public_ip" "gateway" {
  count               = local.create_pip ? 1 : 0
  name                = var.public_ip_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = contains(local.az_enabled_skus, var.gateway_sku) ? var.public_ip_zones : null
  tags                = var.tags
}

resource "azurerm_virtual_network_gateway" "expressroute" {
  count               = local.create_gw ? 1 : 0
  name                = var.gateway_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  type = "ExpressRoute"
  sku  = var.gateway_sku

  remote_vnet_traffic_enabled = var.remote_vnet_traffic_enabled
  virtual_wan_traffic_enabled = var.virtual_wan_traffic_enabled

  ip_configuration {
    name                          = "gwipconf"
    public_ip_address_id          = azurerm_public_ip.gateway[0].id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway[0].id
  }

  tags = var.tags
}
