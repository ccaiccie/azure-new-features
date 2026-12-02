locals {
  create_foundation    = var.enable_lab_foundation
  create_lb            = var.enable_lab_foundation && var.enable_load_balancer
  create_prefix        = local.create_lb && var.enable_public_ip_prefix
  create_inbound_rule  = local.create_lb && var.enable_inbound_rule_with_disabled_snat
  create_outbound_rule = local.create_lb && var.enable_outbound_rule

  frontend_ip_config_name     = "${var.name_prefix}-fe-ip"
  frontend_prefix_config_name = "${var.name_prefix}-fe-prefix"
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_foundation ? 1 : 0
  name     = "${var.name_prefix}-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_foundation ? 1 : 0
  name                = "${var.name_prefix}-vnet"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.42.0.0/16"]
  tags                = var.tags
}

# Private subnet (default_outbound_access_enabled = false) so outbound access
# is governed exclusively by explicit methods such as Load Balancer outbound rules.
resource "azurerm_subnet" "backend" {
  count                           = local.create_foundation ? 1 : 0
  name                            = "snet-backend"
  resource_group_name             = azurerm_resource_group.lab[0].name
  virtual_network_name            = azurerm_virtual_network.lab[0].name
  address_prefixes                = ["10.42.1.0/24"]
  default_outbound_access_enabled = false
}

resource "azurerm_public_ip" "lb_outbound" {
  count               = local.create_lb ? 1 : 0
  name                = "${var.name_prefix}-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_public_ip_prefix" "lb_outbound" {
  count               = local.create_prefix ? 1 : 0
  name                = "${var.name_prefix}-pip-prefix"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  prefix_length       = 31
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_lb" "lab" {
  count               = local.create_lb ? 1 : 0
  name                = "${var.name_prefix}-lb"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = local.frontend_ip_config_name
    public_ip_address_id = azurerm_public_ip.lb_outbound[0].id
  }

  dynamic "frontend_ip_configuration" {
    for_each = local.create_prefix ? [1] : []
    content {
      name                = local.frontend_prefix_config_name
      public_ip_prefix_id = azurerm_public_ip_prefix.lb_outbound[0].id
    }
  }
}

# Configure backend pool by NIC (not IP-only) for secure-by-default outbound behavior.
resource "azurerm_lb_backend_address_pool" "lab" {
  count           = local.create_lb ? 1 : 0
  loadbalancer_id = azurerm_lb.lab[0].id
  name            = "${var.name_prefix}-bepool"
}

resource "azurerm_lb_probe" "http" {
  count           = local.create_inbound_rule ? 1 : 0
  loadbalancer_id = azurerm_lb.lab[0].id
  name            = "${var.name_prefix}-tcp-probe"
  protocol        = "Tcp"
  port            = 80
}

# When sharing a frontend IP between inbound and outbound rules,
# disable_outbound_snat must be true so the outbound rule can manage SNAT.
resource "azurerm_lb_rule" "inbound_http" {
  count                          = local.create_inbound_rule ? 1 : 0
  loadbalancer_id                = azurerm_lb.lab[0].id
  name                           = "${var.name_prefix}-http-in"
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = 80
  frontend_ip_configuration_name = local.frontend_ip_config_name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.lab[0].id]
  probe_id                       = azurerm_lb_probe.http[0].id
  disable_outbound_snat          = true
}

resource "azurerm_lb_outbound_rule" "lab" {
  count                    = local.create_outbound_rule ? 1 : 0
  name                     = "${var.name_prefix}-outbound-rule"
  loadbalancer_id          = azurerm_lb.lab[0].id
  protocol                 = var.outbound_protocol
  backend_address_pool_id  = azurerm_lb_backend_address_pool.lab[0].id
  allocated_outbound_ports = var.allocated_outbound_ports
  idle_timeout_in_minutes  = var.idle_timeout_in_minutes
  enable_tcp_reset         = var.enable_tcp_reset

  frontend_ip_configuration {
    name = local.frontend_ip_config_name
  }

  dynamic "frontend_ip_configuration" {
    for_each = local.create_prefix ? [1] : []
    content {
      name = local.frontend_prefix_config_name
    }
  }

  depends_on = [azurerm_lb_rule.inbound_http]
}
