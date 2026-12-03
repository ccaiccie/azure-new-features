locals {
  create_rg    = var.enable_resource_group
  create_vnet  = var.enable_resource_group && var.enable_vnet
  create_nsg   = local.create_vnet && var.enable_nsg
  create_udr   = local.create_vnet && var.enable_route_table
  create_appgw = local.create_vnet && var.enable_application_gateway && var.enable_private_frontend
}

resource "azurerm_resource_group" "this" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "this" {
  count               = local.create_vnet ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# As of May 5, 2025, new and existing deployments of Private Application Gateway
# require Subnet Delegation to Microsoft.Network/applicationGateways.
resource "azurerm_subnet" "appgw" {
  count                = local.create_vnet ? 1 : 0
  name                 = var.appgw_subnet_name
  resource_group_name  = azurerm_resource_group.this[0].name
  virtual_network_name = azurerm_virtual_network.this[0].name
  address_prefixes     = [var.appgw_subnet_prefix]

  delegation {
    name = "appgw-delegation"

    service_delegation {
      name = "Microsoft.Network/applicationGateways"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action",
      ]
    }
  }
}

resource "azurerm_subnet" "backend" {
  count                = local.create_vnet ? 1 : 0
  name                 = var.backend_subnet_name
  resource_group_name  = azurerm_resource_group.this[0].name
  virtual_network_name = azurerm_virtual_network.this[0].name
  address_prefixes     = [var.backend_subnet_prefix]
}

# Private Application Gateway deployment NSG:
# - No inbound GatewayManager rule required
# - Allow inbound AzureLoadBalancer for health probes
# - Explicit DenyAllInbound and DenyAll outbound rules supported
resource "azurerm_network_security_group" "appgw" {
  count               = local.create_nsg ? 1 : 0
  name                = "nsg-${var.appgw_subnet_name}"
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  tags                = var.tags

  security_rule {
    name                       = "AllowPrivateHttpInbound"
    priority                   = 1028
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = var.appgw_subnet_prefix
  }

  security_rule {
    name                       = "AllowLB"
    priority                   = 1045
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4095
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowToBackend"
    priority                   = 400
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = var.appgw_subnet_prefix
    destination_address_prefix = var.backend_private_ip
  }

  security_rule {
    name                       = "DenyAll"
    priority                   = 4096
    direction                  = "Outbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "appgw" {
  count                     = local.create_nsg ? 1 : 0
  subnet_id                 = azurerm_subnet.appgw[0].id
  network_security_group_id = azurerm_network_security_group.appgw[0].id
}

# Optional route table overriding 0.0.0.0/0 to a hub Virtual Appliance.
resource "azurerm_route_table" "appgw" {
  count               = local.create_udr ? 1 : 0
  name                = "rt-${var.appgw_subnet_name}"
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  tags                = var.tags

  route {
    name                   = "DefaultToNVA"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.nva_next_hop_ip
  }
}

resource "azurerm_subnet_route_table_association" "appgw" {
  count          = local.create_udr ? 1 : 0
  subnet_id      = azurerm_subnet.appgw[0].id
  route_table_id = azurerm_route_table.appgw[0].id
}

# Billable Application Gateway v2 with a private-only frontend IP configuration.
# No Public IP address resource is created or attached.
# Private Link configuration is intentionally omitted because private-only frontends
# do not support Private Link per Microsoft documentation.
# Prerequisite: either register Microsoft.Network/EnableApplicationGatewayNetworkIsolation
# or select the Network Isolated deployment tier.
resource "azurerm_application_gateway" "this" {
  count               = local.create_appgw ? 1 : 0
  name                = var.appgw_name
  resource_group_name = azurerm_resource_group.this[0].name
  location            = azurerm_resource_group.this[0].location
  tags                = var.tags

  sku {
    name = var.appgw_sku_name
    tier = var.appgw_sku_tier
  }

  autoscale_configuration {
    min_capacity = 1
    max_capacity = 2
  }

  gateway_ip_configuration {
    name      = "appgw-ip-config"
    subnet_id = azurerm_subnet.appgw[0].id
  }

  frontend_port {
    name = "feport-http"
    port = 80
  }

  frontend_ip_configuration {
    name                          = "feip-private"
    subnet_id                     = azurerm_subnet.appgw[0].id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.appgw_private_frontend_ip
  }

  backend_address_pool {
    name         = "bepool-internal"
    ip_addresses = [var.backend_private_ip]
  }

  backend_http_settings {
    name                  = "behttp-80"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = "listener-private-http"
    frontend_ip_configuration_name = "feip-private"
    frontend_port_name             = "feport-http"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "rule-private-http"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "listener-private-http"
    backend_address_pool_name  = "bepool-internal"
    backend_http_settings_name = "behttp-80"
  }
}
