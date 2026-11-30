# Safe-by-default Azure Route Server lab.
# Default flags (enable_network = false, enable_route_server = false, enable_bgp_connection = false)
# ensure `terraform apply` creates ZERO billable resources unless explicitly opted in.

resource "azurerm_resource_group" "hub" {
  count    = var.enable_network ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "hub" {
  count               = var.enable_network ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.hub[0].location
  resource_group_name = azurerm_resource_group.hub[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# Dedicated subnet required by Azure Route Server.
# Must be named exactly "RouteServerSubnet", sized /26 or larger per current Microsoft Learn docs,
# and must NOT have an NSG or UDR route table associated.
resource "azurerm_subnet" "route_server" {
  count                = var.enable_network ? 1 : 0
  name                 = "RouteServerSubnet"
  resource_group_name  = azurerm_resource_group.hub[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = [var.route_server_subnet_prefix]
}

resource "azurerm_subnet" "nva" {
  count                = var.enable_network ? 1 : 0
  name                 = "snet-nva"
  resource_group_name  = azurerm_resource_group.hub[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = [var.nva_subnet_prefix]
}

# Standard Static IPv4 Public IP required for Azure Route Server backend management.
# Billable resource: only created when both enable_network and enable_route_server are true.
resource "azurerm_public_ip" "route_server" {
  count               = var.enable_network && var.enable_route_server ? 1 : 0
  name                = var.public_ip_name
  location            = azurerm_resource_group.hub[0].location
  resource_group_name = azurerm_resource_group.hub[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# Azure Route Server (ASN is always 65515, deployed as two managed instances).
# Billable hourly until deleted. Deployment typically takes 30-60 minutes.
resource "azurerm_route_server" "hub" {
  count                            = var.enable_network && var.enable_route_server ? 1 : 0
  name                             = var.route_server_name
  resource_group_name              = azurerm_resource_group.hub[0].name
  location                         = azurerm_resource_group.hub[0].location
  sku                              = "Standard"
  public_ip_address_id             = azurerm_public_ip.route_server[0].id
  subnet_id                        = azurerm_subnet.route_server[0].id
  branch_to_branch_traffic_enabled = var.branch_to_branch_traffic_enabled
  hub_routing_preference           = var.hub_routing_preference
  tags                             = var.tags
}

# Example BGP peering on the Azure Route Server side.
# Remember: peering must also be configured on the NVA to BOTH Route Server instance IPs
# with remote-as 65515 and ebgp-multihop enabled.
resource "azurerm_route_server_bgp_connection" "nva" {
  count           = var.enable_network && var.enable_route_server && var.enable_bgp_connection ? 1 : 0
  name            = var.nva_peer_name
  route_server_id = azurerm_route_server.hub[0].id
  peer_asn        = var.nva_peer_asn
  peer_ip         = var.nva_peer_ip
}
