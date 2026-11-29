locals {
  create_regional = var.enable_regional_load_balancer
  create_global   = var.enable_global_load_balancer && var.enable_regional_load_balancer
}

# ---------------------------------------------------------------------------
# Resource Groups (created only when the corresponding feature flag is true)
# ---------------------------------------------------------------------------
resource "azurerm_resource_group" "regional_r1" {
  count    = local.create_regional ? 1 : 0
  name     = "${var.project_prefix}-r1-rg"
  location = var.region_1
  tags     = var.tags
}

resource "azurerm_resource_group" "regional_r2" {
  count    = local.create_regional ? 1 : 0
  name     = "${var.project_prefix}-r2-rg"
  location = var.region_2
  tags     = var.tags
}

resource "azurerm_resource_group" "global" {
  count    = local.create_global ? 1 : 0
  name     = "${var.project_prefix}-global-rg"
  location = var.home_region
  tags     = var.tags
}

# ---------------------------------------------------------------------------
# Regional Standard Load Balancer 1 (Region 1)
# ---------------------------------------------------------------------------
resource "azurerm_public_ip" "regional_r1" {
  count               = local.create_regional ? 1 : 0
  name                = "${var.project_prefix}-r1-pip"
  resource_group_name = azurerm_resource_group.regional_r1[0].name
  location            = azurerm_resource_group.regional_r1[0].location
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier            = "Regional"
  tags                = var.tags
}

resource "azurerm_lb" "regional_r1" {
  count               = local.create_regional ? 1 : 0
  name                = "${var.project_prefix}-r1-lb"
  resource_group_name = azurerm_resource_group.regional_r1[0].name
  location            = azurerm_resource_group.regional_r1[0].location
  sku                 = "Standard"
  sku_tier            = "Regional"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "r1-frontend"
    public_ip_address_id = azurerm_public_ip.regional_r1[0].id
  }
}

resource "azurerm_lb_backend_address_pool" "regional_r1" {
  count           = local.create_regional ? 1 : 0
  name            = "r1-backend-pool"
  loadbalancer_id = azurerm_lb.regional_r1[0].id
}

resource "azurerm_lb_probe" "regional_r1" {
  count               = local.create_regional ? 1 : 0
  name                = "r1-tcp-probe"
  loadbalancer_id     = azurerm_lb.regional_r1[0].id
  protocol            = "Tcp"
  port                = var.backend_port
  interval_in_seconds = 5
}

resource "azurerm_lb_rule" "regional_r1" {
  count                          = local.create_regional ? 1 : 0
  name                           = "r1-http-rule"
  loadbalancer_id                = azurerm_lb.regional_r1[0].id
  protocol                       = "Tcp"
  frontend_port                  = var.frontend_port
  backend_port                   = var.backend_port
  frontend_ip_configuration_name = "r1-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.regional_r1[0].id]
  probe_id                       = azurerm_lb_probe.regional_r1[0].id
  floating_ip_enabled            = var.enable_floating_ip
}

# ---------------------------------------------------------------------------
# Regional Standard Load Balancer 2 (Region 2)
# ---------------------------------------------------------------------------
resource "azurerm_public_ip" "regional_r2" {
  count               = local.create_regional ? 1 : 0
  name                = "${var.project_prefix}-r2-pip"
  resource_group_name = azurerm_resource_group.regional_r2[0].name
  location            = azurerm_resource_group.regional_r2[0].location
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier            = "Regional"
  tags                = var.tags
}

resource "azurerm_lb" "regional_r2" {
  count               = local.create_regional ? 1 : 0
  name                = "${var.project_prefix}-r2-lb"
  resource_group_name = azurerm_resource_group.regional_r2[0].name
  location            = azurerm_resource_group.regional_r2[0].location
  sku                 = "Standard"
  sku_tier            = "Regional"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "r2-frontend"
    public_ip_address_id = azurerm_public_ip.regional_r2[0].id
  }
}

resource "azurerm_lb_backend_address_pool" "regional_r2" {
  count           = local.create_regional ? 1 : 0
  name            = "r2-backend-pool"
  loadbalancer_id = azurerm_lb.regional_r2[0].id
}

resource "azurerm_lb_probe" "regional_r2" {
  count               = local.create_regional ? 1 : 0
  name                = "r2-tcp-probe"
  loadbalancer_id     = azurerm_lb.regional_r2[0].id
  protocol            = "Tcp"
  port                = var.backend_port
  interval_in_seconds = 5
}

resource "azurerm_lb_rule" "regional_r2" {
  count                          = local.create_regional ? 1 : 0
  name                           = "r2-http-rule"
  loadbalancer_id                = azurerm_lb.regional_r2[0].id
  protocol                       = "Tcp"
  frontend_port                  = var.frontend_port
  backend_port                   = var.backend_port
  frontend_ip_configuration_name = "r2-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.regional_r2[0].id]
  probe_id                       = azurerm_lb_probe.regional_r2[0].id
  floating_ip_enabled            = var.enable_floating_ip
}

# ---------------------------------------------------------------------------
# Cross-Region (Global-tier) Standard Load Balancer in Home Region
# ---------------------------------------------------------------------------
resource "azurerm_public_ip" "global" {
  count               = local.create_global ? 1 : 0
  name                = "${var.project_prefix}-global-pip"
  resource_group_name = azurerm_resource_group.global[0].name
  location            = azurerm_resource_group.global[0].location
  allocation_method   = "Static"
  sku                 = "Standard"
  sku_tier            = "Global"
  tags                = var.tags
}

resource "azurerm_lb" "global" {
  count               = local.create_global ? 1 : 0
  name                = "${var.project_prefix}-global-lb"
  resource_group_name = azurerm_resource_group.global[0].name
  location            = azurerm_resource_group.global[0].location
  sku                 = "Standard"
  sku_tier            = "Global"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "global-frontend"
    public_ip_address_id = azurerm_public_ip.global[0].id
  }
}

resource "azurerm_lb_backend_address_pool" "global" {
  count           = local.create_global ? 1 : 0
  name            = "global-backend-pool"
  loadbalancer_id = azurerm_lb.global[0].id
}

resource "azurerm_lb_backend_address_pool_address" "global_to_r1" {
  count                               = local.create_global ? 1 : 0
  name                                = "regional-lb-r1"
  backend_address_pool_id             = azurerm_lb_backend_address_pool.global[0].id
  backend_address_ip_configuration_id = azurerm_lb.regional_r1[0].frontend_ip_configuration[0].id
}

resource "azurerm_lb_backend_address_pool_address" "global_to_r2" {
  count                               = local.create_global ? 1 : 0
  name                                = "regional-lb-r2"
  backend_address_pool_id             = azurerm_lb_backend_address_pool.global[0].id
  backend_address_ip_configuration_id = azurerm_lb.regional_r2[0].frontend_ip_configuration[0].id
}

# Official rule: backend_port on the Global LB rule MUST match the frontend_port
# of the load-balancing rule (or inbound NAT rule) on each regional Standard LB.
resource "azurerm_lb_rule" "global_http" {
  count                          = local.create_global ? 1 : 0
  name                           = "global-http-rule"
  loadbalancer_id                = azurerm_lb.global[0].id
  protocol                       = "Tcp"
  frontend_port                  = var.frontend_port
  backend_port                   = var.frontend_port
  frontend_ip_configuration_name = "global-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.global[0].id]
  floating_ip_enabled            = var.enable_floating_ip
}
