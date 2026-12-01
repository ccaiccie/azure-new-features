locals {
  deploy_network       = var.enable_lab_network
  deploy_lb            = var.enable_lab_network && var.enable_standard_lb
  deploy_lb_rule       = local.deploy_lb && var.enable_lb_rule_tcp_reset
  deploy_nat_rule      = local.deploy_lb && var.enable_inbound_nat_rule_tcp_reset
  deploy_outbound_rule = local.deploy_lb && var.enable_outbound_rule_tcp_reset
}

resource "azurerm_resource_group" "lab" {
  count    = local.deploy_network ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.deploy_network ? 1 : 0
  name                = "${var.name_prefix}-vnet"
  address_space       = ["10.240.0.0/16"]
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

resource "azurerm_subnet" "backend" {
  count                = local.deploy_network ? 1 : 0
  name                 = "snet-backend-lab"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = ["10.240.1.0/24"]
}

resource "azurerm_public_ip" "lb_frontend" {
  count               = local.deploy_network ? 1 : 0
  name                = "${var.name_prefix}-pip-inbound"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  # Note per official docs: if a load balancer rule or inbound NAT rule specifies an idle
  # timeout different from the frontend Public IP idle timeout, the frontend IP idle timeout
  # takes precedence for inbound traffic. Align this value deliberately when deploying.
  idle_timeout_in_minutes = var.lb_rule_idle_timeout_minutes
  tags                    = var.tags
}

resource "azurerm_public_ip" "lb_outbound" {
  count               = local.deploy_outbound_rule ? 1 : 0
  name                = "${var.name_prefix}-pip-outbound"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_lb" "lab" {
  count               = local.deploy_lb ? 1 : 0
  name                = "${var.name_prefix}-lb"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "fe-inbound"
    public_ip_address_id = azurerm_public_ip.lb_frontend[0].id
  }

  dynamic "frontend_ip_configuration" {
    for_each = local.deploy_outbound_rule ? [1] : []
    content {
      name                 = "fe-outbound"
      public_ip_address_id = azurerm_public_ip.lb_outbound[0].id
    }
  }
}

resource "azurerm_lb_backend_address_pool" "lab" {
  count           = local.deploy_lb ? 1 : 0
  name            = "bepool-lab"
  loadbalancer_id = azurerm_lb.lab[0].id
}

resource "azurerm_lb_probe" "http" {
  count           = local.deploy_lb_rule ? 1 : 0
  name            = "probe-tcp-80"
  loadbalancer_id = azurerm_lb.lab[0].id
  protocol        = "Tcp"
  port            = 80
}

resource "azurerm_lb_rule" "tcp_reset_demo" {
  count                          = local.deploy_lb_rule ? 1 : 0
  name                           = "rule-tcp-80-reset"
  loadbalancer_id                = azurerm_lb.lab[0].id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = "fe-inbound"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.lab[0].id]
  probe_id                       = azurerm_lb_probe.http[0].id
  idle_timeout_in_minutes        = var.lb_rule_idle_timeout_minutes
  enable_tcp_reset               = var.lb_rule_enable_tcp_reset
  disable_outbound_snat          = local.deploy_outbound_rule
}

resource "azurerm_lb_nat_rule" "tcp_reset_demo" {
  count                          = local.deploy_nat_rule ? 1 : 0
  name                           = "nat-tcp-2222-reset"
  resource_group_name            = azurerm_resource_group.lab[0].name
  loadbalancer_id                = azurerm_lb.lab[0].id
  protocol                       = "Tcp"
  frontend_port                  = 2222
  backend_port                   = 22
  frontend_ip_configuration_name = "fe-inbound"
  idle_timeout_in_minutes        = var.nat_rule_idle_timeout_minutes
  enable_tcp_reset               = var.nat_rule_enable_tcp_reset
}

resource "azurerm_lb_outbound_rule" "tcp_reset_demo" {
  count                    = local.deploy_outbound_rule ? 1 : 0
  name                     = "outbound-tcp-reset"
  loadbalancer_id          = azurerm_lb.lab[0].id
  protocol                 = "Tcp"
  backend_address_pool_id  = azurerm_lb_backend_address_pool.lab[0].id
  idle_timeout_in_minutes  = var.outbound_rule_idle_timeout_minutes
  enable_tcp_reset         = var.outbound_rule_enable_tcp_reset
  allocated_outbound_ports = 1024

  frontend_ip_configuration {
    name = "fe-outbound"
  }
}
