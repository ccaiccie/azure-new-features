locals {
  create_rg    = var.enable_resource_group
  create_net   = var.enable_resource_group && var.enable_network
  create_appgw = var.enable_resource_group && var.enable_network && var.enable_application_gateway

  frontend_port_name      = "${var.prefix}-feport-80"
  frontend_ip_config_name = "${var.prefix}-feip-public"
  backend_pool_name       = "${var.prefix}-bepool"
  http_setting_name       = "${var.prefix}-be-http-settings"
  listener_name           = "${var.prefix}-http-listener"
  routing_rule_name       = "${var.prefix}-routing-rule"
  custom_probe_name       = "${var.prefix}-custom-probe"
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = "${var.prefix}-rg"
  location = var.location

  tags = {
    environment = "lab-isolated"
    purpose     = "azure-appgw-health-probes"
  }
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_net ? 1 : 0
  name                = "${var.prefix}-vnet"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "appgw" {
  count                = local.create_net ? 1 : 0
  name                 = "snet-appgw"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.appgw_subnet_prefix]
}

resource "azurerm_network_security_group" "appgw" {
  count               = local.create_net ? 1 : 0
  name                = "${var.prefix}-appgw-nsg"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  # Required for Standard deployment tier v2 SKU without Network Isolation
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

  # Required for Azure Load Balancer health probes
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

  security_rule {
    name                       = "Allow-HTTP-Inbound-Lab"
    priority                   = 120
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "appgw" {
  count                     = local.create_net ? 1 : 0
  subnet_id                 = azurerm_subnet.appgw[0].id
  network_security_group_id = azurerm_network_security_group.appgw[0].id
}

resource "azurerm_public_ip" "appgw" {
  count               = local.create_net ? 1 : 0
  name                = "${var.prefix}-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_application_gateway" "lab" {
  count               = local.create_appgw ? 1 : 0
  name                = "${var.prefix}-gw"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  sku {
    name     = "Standard_v2"
    tier     = "Standard_v2"
    capacity = 1
  }

  gateway_ip_configuration {
    name      = "${var.prefix}-gw-ipcfg"
    subnet_id = azurerm_subnet.appgw[0].id
  }

  frontend_port {
    name = local.frontend_port_name
    port = 80
  }

  frontend_ip_configuration {
    name                 = local.frontend_ip_config_name
    public_ip_address_id = azurerm_public_ip.appgw[0].id
  }

  backend_address_pool {
    name         = local.backend_pool_name
    ip_addresses = var.backend_ip_addresses
  }

  # Custom health probe: only actively monitors backend pool when linked to
  # backend_http_settings that is associated with a listener via a routing rule.
  probe {
    name                                      = local.custom_probe_name
    protocol                                  = var.probe_protocol
    host                                      = var.probe_host
    path                                      = var.probe_path
    port                                      = var.probe_port
    interval                                  = var.probe_interval_seconds
    timeout                                   = var.probe_timeout_seconds
    unhealthy_threshold                       = var.probe_unhealthy_threshold
    minimum_servers                           = var.probe_min_servers
    pick_host_name_from_backend_http_settings = false

    match {
      status_code = var.probe_match_status_codes
      body        = var.probe_match_body
    }
  }

  backend_http_settings {
    name                  = local.http_setting_name
    cookie_based_affinity = "Disabled"
    port                  = var.backend_port
    protocol              = var.probe_protocol
    request_timeout       = 20
    probe_name            = local.custom_probe_name

    connection_draining {
      enabled           = true
      drain_timeout_sec = var.connection_draining_timeout_seconds
    }
  }

  http_listener {
    name                           = local.listener_name
    frontend_ip_configuration_name = local.frontend_ip_config_name
    frontend_port_name             = local.frontend_port_name
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = local.routing_rule_name
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = local.listener_name
    backend_address_pool_name  = local.backend_pool_name
    backend_http_settings_name = local.http_setting_name
  }
}
