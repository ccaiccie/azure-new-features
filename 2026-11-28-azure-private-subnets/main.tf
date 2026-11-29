# Free scaffolding: Resource Group, Virtual Network, and Private Subnet.
# Resource Groups, Virtual Networks, and Subnets have no hourly SKU charge.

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

# IMPORTANT: The azurerm provider (verified on v5.15.0, Microsoft.Network 2025-07-01)
# defaults default_outbound_access_enabled to true.
# Explicitly set it to false to make this a Private Subnet (defaultOutboundAccess = false).
resource "azurerm_subnet" "private" {
  name                            = var.private_subnet_name
  resource_group_name             = azurerm_resource_group.lab.name
  virtual_network_name            = azurerm_virtual_network.lab.name
  address_prefixes                = [var.private_subnet_prefix]
  default_outbound_access_enabled = false
}

# =============================================================================
# OPT-IN BILLABLE RESOURCES (DEFAULT OFF: enable_nat_gateway = false)
# Enabling this block creates a Standard Static Public IP and Standard NAT
# Gateway, which bill hourly (and per GB processed) until destroyed.
# =============================================================================

resource "azurerm_public_ip" "nat" {
  count               = var.enable_nat_gateway ? 1 : 0
  name                = var.public_ip_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_nat_gateway" "lab" {
  count               = var.enable_nat_gateway ? 1 : 0
  name                = var.nat_gateway_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku_name            = "Standard"
  tags                = var.tags
}

resource "azurerm_nat_gateway_public_ip_association" "lab" {
  count                = var.enable_nat_gateway ? 1 : 0
  nat_gateway_id       = azurerm_nat_gateway.lab[0].id
  public_ip_address_id = azurerm_public_ip.nat[0].id
}

resource "azurerm_subnet_nat_gateway_association" "lab" {
  count          = var.enable_nat_gateway ? 1 : 0
  subnet_id      = azurerm_subnet.private.id
  nat_gateway_id = azurerm_nat_gateway.lab[0].id
}
