# ============================================================================
# Azure DNS Private Resolver Opt-In Practice Lab
#
# COST WARNING:
#   Azure DNS Private Resolver inbound and outbound endpoints bill hourly
#   until deleted (~$180/month per endpoint, ~$2.50/month per ruleset in
#   US East, prorated to hours). Every resource below is gated behind
#   var.create_resolver (default = false).
# ============================================================================

resource "azurerm_resource_group" "lab" {
  count    = var.create_resolver ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "hub" {
  count               = var.create_resolver ? 1 : 0
  name                = "vnet-hub-dns"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  address_space       = [var.hub_vnet_address_space]
  tags                = var.tags
}

resource "azurerm_subnet" "inbound" {
  count                = var.create_resolver ? 1 : 0
  name                 = "snet-dns-inbound"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = [var.inbound_subnet_prefix]

  delegation {
    name = "Microsoft.Network.dnsResolvers"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet" "outbound" {
  count                = var.create_resolver ? 1 : 0
  name                 = "snet-dns-outbound"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = [var.outbound_subnet_prefix]

  delegation {
    name = "Microsoft.Network.dnsResolvers"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_virtual_network" "spoke" {
  count               = var.create_resolver ? 1 : 0
  name                = "vnet-spoke-app"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  address_space       = [var.spoke_vnet_address_space]
  tags                = var.tags
}

resource "azurerm_private_dns_zone" "lab" {
  count               = var.create_resolver ? 1 : 0
  name                = var.private_dns_zone_name
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub" {
  count                 = var.create_resolver ? 1 : 0
  name                  = "link-hub-to-zone"
  resource_group_name   = azurerm_resource_group.lab[0].name
  private_dns_zone_name = azurerm_private_dns_zone.lab[0].name
  virtual_network_id    = azurerm_virtual_network.hub[0].id
  registration_enabled  = false
  tags                  = var.tags
}

resource "azurerm_private_dns_resolver" "lab" {
  count               = var.create_resolver ? 1 : 0
  name                = "dnspr-hub-lab"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  virtual_network_id  = azurerm_virtual_network.hub[0].id
  tags                = var.tags
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "lab" {
  count                   = var.create_resolver ? 1 : 0
  name                    = "in-hub-lab"
  private_dns_resolver_id = azurerm_private_dns_resolver.lab[0].id
  location                = azurerm_private_dns_resolver.lab[0].location
  tags                    = var.tags

  ip_configurations {
    subnet_id                    = azurerm_subnet.inbound[0].id
    private_ip_allocation_method = var.inbound_ip_allocation_method
    private_ip_address           = var.inbound_ip_allocation_method == "Static" ? var.inbound_static_ip : null
  }
}

resource "azurerm_private_dns_resolver_outbound_endpoint" "lab" {
  count                   = var.create_resolver ? 1 : 0
  name                    = "out-hub-lab"
  private_dns_resolver_id = azurerm_private_dns_resolver.lab[0].id
  location                = azurerm_private_dns_resolver.lab[0].location
  subnet_id               = azurerm_subnet.outbound[0].id
  tags                    = var.tags
}

resource "azurerm_private_dns_resolver_dns_forwarding_ruleset" "lab" {
  count                                      = var.create_resolver ? 1 : 0
  name                                       = "ruleset-hybrid-lab"
  resource_group_name                        = azurerm_resource_group.lab[0].name
  location                                   = azurerm_resource_group.lab[0].location
  private_dns_resolver_outbound_endpoint_ids = [azurerm_private_dns_resolver_outbound_endpoint.lab[0].id]
  tags                                       = var.tags
}

resource "azurerm_private_dns_resolver_forwarding_rule" "onprem" {
  count                     = var.create_resolver ? 1 : 0
  name                      = "rule-onprem-corp"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.lab[0].id
  domain_name               = var.forwarding_domain_name
  enabled                   = true

  dynamic "target_dns_servers" {
    for_each = var.onprem_dns_servers
    content {
      ip_address = target_dns_servers.value
      port       = 53
    }
  }
}

resource "azurerm_private_dns_resolver_virtual_network_link" "spoke" {
  count                     = var.create_resolver ? 1 : 0
  name                      = "link-spoke-to-ruleset"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.lab[0].id
  virtual_network_id        = azurerm_virtual_network.spoke[0].id
}
