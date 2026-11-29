locals {
  create_lb       = var.enable_load_balancer
  create_ha_ports = var.enable_load_balancer && var.enable_ha_ports
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_lb ? 1 : 0
  name     = "${var.prefix}-rg"
  location = var.location

  tags = {
    lab   = "azure-lb-ha-ports"
    owner = "network-technician"
  }
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_lb ? 1 : 0
  name                = "${var.prefix}-vnet"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "nva" {
  count                = local.create_lb ? 1 : 0
  name                 = "nva-subnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.nva_subnet_prefix]
}

resource "azurerm_lb" "internal" {
  count               = local.create_lb ? 1 : 0
  name                = "${var.prefix}-ilb"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "Standard"

  frontend_ip_configuration {
    name                          = "ilb-frontend"
    subnet_id                     = azurerm_subnet.nva[0].id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.lb_private_ip_address
  }
}

resource "azurerm_lb_backend_address_pool" "nva" {
  count           = local.create_lb ? 1 : 0
  loadbalancer_id = azurerm_lb.internal[0].id
  name            = "nva-backend-pool"
}

resource "azurerm_lb_probe" "nva_health" {
  count               = local.create_lb ? 1 : 0
  loadbalancer_id     = azurerm_lb.internal[0].id
  name                = "nva-health-probe"
  protocol            = var.probe_protocol
  port                = var.probe_port
  request_path        = var.probe_protocol == "Tcp" ? null : var.probe_request_path
  interval_in_seconds = 5
  number_of_probes    = 2
}

resource "azurerm_lb_rule" "ha_ports" {
  count                          = local.create_ha_ports ? 1 : 0
  loadbalancer_id                = azurerm_lb.internal[0].id
  name                           = "ha-ports-all-flows"
  protocol                       = "All"
  frontend_port                  = 0
  backend_port                   = 0
  frontend_ip_configuration_name = "ilb-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.nva[0].id]
  probe_id                       = azurerm_lb_probe.nva_health[0].id
  floating_ip_enabled            = var.enable_floating_ip
  idle_timeout_in_minutes        = var.idle_timeout_in_minutes
  tcp_reset_enabled              = var.enable_tcp_reset
}
