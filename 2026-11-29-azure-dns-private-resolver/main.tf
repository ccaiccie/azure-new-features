locals {
  create_network  = var.enable_network
  create_resolver = var.enable_network && var.enable_dns_resolver
  create_zone     = var.enable_network && var.enable_private_dns_zone
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_network ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "hub" {
  count               = local.create_network ? 1 : 0
  name                = var.hub_vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = [var.hub_vnet_cidr]
  tags                = var.tags
}

resource "azurerm_network_security_group" "inbound_dns" {
  count               = local.create_network ? 1 : 0
  name                = "nsg-dns-inbound"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags

  security_rule {
    name                       = "AllowTrustedDnsUdp53"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = "53"
    source_address_prefixes    = var.allowed_dns_source_cidrs
    destination_address_prefix = var.inbound_subnet_cidr
  }

  security_rule {
    name                       = "AllowTrustedDnsTcp53"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "53"
    source_address_prefixes    = var.allowed_dns_source_cidrs
    destination_address_prefix = var.inbound_subnet_cidr
  }

  security_rule {
    name                       = "DenyOtherInboundDns"
    priority                   = 400
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "53"
    source_address_prefix      = "*"
    destination_address_prefix = var.inbound_subnet_cidr
  }
}

resource "azurerm_subnet" "inbound" {
  count                = local.create_network ? 1 : 0
  name                 = "snet-dns-inbound"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = [var.inbound_subnet_cidr]

  delegation {
    name = "dns-resolver-delegation"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "inbound" {
  count                     = local.create_network ? 1 : 0
  subnet_id                 = azurerm_subnet.inbound[0].id
  network_security_group_id = azurerm_network_security_group.inbound_dns[0].id
}

resource "azurerm_subnet" "outbound" {
  count                = local.create_network ? 1 : 0
  name                 = "snet-dns-outbound"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = [var.outbound_subnet_cidr]

  delegation {
    name = "dns-resolver-delegation"
    service_delegation {
      name    = "Microsoft.Network/dnsResolvers"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_private_dns_zone" "app" {
  count               = local.create_zone ? 1 : 0
  name                = var.private_dns_zone_name
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "hub" {
  count                 = local.create_zone ? 1 : 0
  name                  = "link-hub-private-dns"
  resource_group_name   = azurerm_resource_group.lab[0].name
  private_dns_zone_name = azurerm_private_dns_zone.app[0].name
  virtual_network_id    = azurerm_virtual_network.hub[0].id
  registration_enabled  = false
  tags                  = var.tags
}

resource "azurerm_private_dns_a_record" "sample_endpoint" {
  count               = local.create_zone ? 1 : 0
  name                = "app"
  zone_name           = azurerm_private_dns_zone.app[0].name
  resource_group_name = azurerm_resource_group.lab[0].name
  ttl                 = 300
  records             = ["10.10.10.20"]
}

resource "azurerm_private_dns_resolver" "hub" {
  count               = local.create_resolver ? 1 : 0
  name                = "dnspr-hub-lab"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  virtual_network_id  = azurerm_virtual_network.hub[0].id
  tags                = var.tags
}

resource "azurerm_private_dns_resolver_inbound_endpoint" "hub" {
  count                   = local.create_resolver ? 1 : 0
  name                    = "in-hub-lab"
  private_dns_resolver_id = azurerm_private_dns_resolver.hub[0].id
  location                = azurerm_private_dns_resolver.hub[0].location
  tags                    = var.tags

  ip_configurations {
    private_ip_allocation_method = "Dynamic"
    subnet_id                    = azurerm_subnet.inbound[0].id
  }
}

resource "azurerm_private_dns_resolver_outbound_endpoint" "hub" {
  count                   = local.create_resolver ? 1 : 0
  name                    = "out-hub-lab"
  private_dns_resolver_id = azurerm_private_dns_resolver.hub[0].id
  location                = azurerm_private_dns_resolver.hub[0].location
  subnet_id               = azurerm_subnet.outbound[0].id
  tags                    = var.tags
}

resource "azurerm_private_dns_resolver_dns_forwarding_ruleset" "onprem" {
  count                                      = local.create_resolver ? 1 : 0
  name                                       = "ruleset-onprem-lab"
  resource_group_name                        = azurerm_resource_group.lab[0].name
  location                                   = azurerm_resource_group.lab[0].location
  private_dns_resolver_outbound_endpoint_ids = [azurerm_private_dns_resolver_outbound_endpoint.hub[0].id]
  tags                                       = var.tags
}

resource "azurerm_private_dns_resolver_forwarding_rule" "onprem_domain" {
  count                     = local.create_resolver ? 1 : 0
  name                      = "rule-onprem-corp"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.onprem[0].id
  domain_name               = var.onprem_forward_domain
  enabled                   = true

  dynamic "target_dns_servers" {
    for_each = var.onprem_dns_servers
    content {
      ip_address = target_dns_servers.value.ip_address
      port       = target_dns_servers.value.port
    }
  }
}

resource "azurerm_private_dns_resolver_virtual_network_link" "hub_ruleset" {
  count                     = local.create_resolver ? 1 : 0
  name                      = "link-hub-to-onprem-ruleset"
  dns_forwarding_ruleset_id = azurerm_private_dns_resolver_dns_forwarding_ruleset.onprem[0].id
  virtual_network_id        = azurerm_virtual_network.hub[0].id
}
