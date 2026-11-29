locals {
  gateway_name          = "${var.prefix}-appgw"
  pl_config_name        = "${var.prefix}-plcfg"
  frontend_ip_name      = "appGwPublicFrontendIp"
  frontend_port_name    = "port-80"
  listener_name         = "http-listener-80"
  backend_pool_name     = "default-backend-pool"
  backend_settings_name = "default-http-settings"
  routing_rule_name     = "default-routing-rule"
}

resource "azurerm_resource_group" "this" {
  name     = "${var.prefix}-rg"
  location = var.location
}

# ------------------------------------------------------------------------------
# Provider VNet (hosts Application Gateway subnet + dedicated Private Link subnet)
# ------------------------------------------------------------------------------
resource "azurerm_virtual_network" "provider" {
  name                = "${var.prefix}-provider-vnet"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = [var.provider_vnet_cidr]
}

resource "azurerm_subnet" "appgw" {
  name                 = "snet-appgw"
  resource_group_name  = azurerm_resource_group.this.name
  virtual_network_name = azurerm_virtual_network.provider.name
  address_prefixes     = [var.appgw_subnet_cidr]
}

# Dedicated Private Link subnet: MUST NOT be the Application Gateway subnet,
# and Private Link Service Network Policies MUST be disabled.
resource "azurerm_subnet" "privatelink" {
  name                                          = "snet-appgw-privatelink"
  resource_group_name                           = azurerm_resource_group.this.name
  virtual_network_name                          = azurerm_virtual_network.provider.name
  address_prefixes                              = [var.privatelink_subnet_cidr]
  private_link_service_network_policies_enabled = false
}

# NSG for the Application Gateway subnet:
# Always preserves required GatewayManager (65200-65535) management traffic.
# Optionally blocks public Internet inbound traffic to listener port 80.
resource "azurerm_network_security_group" "appgw" {
  name                = "${var.prefix}-appgw-nsg"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  security_rule {
    name                       = "Allow-GatewayManager-v2"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "65200-65535"
    source_address_prefix      = "GatewayManager"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-AzureLoadBalancer"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }

  dynamic "security_rule" {
    for_each = var.block_public_inbound ? [1] : []
    content {
      name                       = "Deny-Internet-Inbound-HTTP"
      priority                   = 200
      direction                  = "Inbound"
      access                     = "Deny"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = "80"
      source_address_prefix      = "Internet"
      destination_address_prefix = var.appgw_subnet_cidr
    }
  }
}

resource "azurerm_subnet_network_security_group_association" "appgw" {
  subnet_id                 = azurerm_subnet.appgw.id
  network_security_group_id = azurerm_network_security_group.appgw.id
}

# ------------------------------------------------------------------------------
# Consumer VNet (separate VNet — no peering required to reach the gateway)
# ------------------------------------------------------------------------------
resource "azurerm_virtual_network" "consumer" {
  name                = "${var.prefix}-consumer-vnet"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  address_space       = [var.consumer_vnet_cidr]
}

resource "azurerm_subnet" "consumer_pe" {
  name                              = "snet-private-endpoints"
  resource_group_name               = azurerm_resource_group.this.name
  virtual_network_name              = azurerm_virtual_network.consumer.name
  address_prefixes                  = [var.consumer_pe_subnet_cidr]
  private_endpoint_network_policies = "Disabled"
}

# ------------------------------------------------------------------------------
# Billable Resources (GATED OFF BY DEFAULT: enable_application_gateway = false)
# ------------------------------------------------------------------------------
resource "azurerm_public_ip" "appgw" {
  count               = var.enable_application_gateway ? 1 : 0
  name                = "${var.prefix}-appgw-pip"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_application_gateway" "this" {
  count               = var.enable_application_gateway ? 1 : 0
  name                = local.gateway_name
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name

  sku {
    name     = var.sku_name
    tier     = var.sku_name
    capacity = 1
  }

  gateway_ip_configuration {
    name      = "gateway-ip-config"
    subnet_id = azurerm_subnet.appgw.id
  }

  # Dedicated Private Link configuration:
  # - Dedicated subnet (snet-appgw-privatelink)
  # - Dynamic allocation ONLY (Static is not supported by Azure)
  # - Up to 8 IP configurations max (each supports up to 65,536 concurrent TCP connections)
  private_link_configuration {
    name = local.pl_config_name

    ip_configuration {
      name                          = "pl-ip-config-01"
      subnet_id                     = azurerm_subnet.privatelink.id
      private_ip_address_allocation = "Dynamic"
      primary                       = true
    }
  }

  # Frontend IP associated with the Private Link configuration
  frontend_ip_configuration {
    name                            = local.frontend_ip_name
    public_ip_address_id            = azurerm_public_ip.appgw[0].id
    private_link_configuration_name = local.pl_config_name
  }

  frontend_port {
    name = local.frontend_port_name
    port = 80
  }

  # An active listener on the target frontend IP is required for Private Link
  http_listener {
    name                           = local.listener_name
    frontend_ip_configuration_name = local.frontend_ip_name
    frontend_port_name             = local.frontend_port_name
    protocol                       = "Http"
  }

  backend_address_pool {
    name = local.backend_pool_name
  }

  backend_http_settings {
    name                  = local.backend_settings_name
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  request_routing_rule {
    name                       = local.routing_rule_name
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = local.listener_name
    backend_address_pool_name  = local.backend_pool_name
    backend_http_settings_name = local.backend_settings_name
  }
}

# Consumer Private Endpoint (GATED OFF BY DEFAULT)
# Note: Application Gateway Private Link has no Alias property — reference Resource ID.
# Note: subresource_names MUST match the Application Gateway frontend IP configuration name.
resource "azurerm_private_endpoint" "appgw" {
  count               = var.enable_application_gateway && var.enable_private_endpoint ? 1 : 0
  name                = "${var.prefix}-pe"
  location            = azurerm_resource_group.this.location
  resource_group_name = azurerm_resource_group.this.name
  subnet_id           = azurerm_subnet.consumer_pe.id

  private_service_connection {
    name                           = "${var.prefix}-pl-conn"
    private_connection_resource_id = azurerm_application_gateway.this[0].id
    subresource_names              = [local.frontend_ip_name]
    is_manual_connection           = var.is_manual_connection
    request_message                = var.is_manual_connection ? "Lab Private Endpoint connection request" : null
  }
}
