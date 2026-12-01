locals {
  create_network     = var.enable_lab_network
  create_lb          = var.enable_lab_network && var.enable_standard_lb
  create_diagnostics = local.create_lb && var.enable_diagnostic_setting
  create_alerts      = local.create_lb && var.enable_metric_alerts
}

# ---------------------------------------------------------------------------
# 1. Optional Lab Resource Group & VNet (gated by enable_lab_network)
# ---------------------------------------------------------------------------

resource "azurerm_resource_group" "lab" {
  count    = local.create_network ? 1 : 0
  name     = "${var.prefix}-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_network ? 1 : 0
  name                = "${var.prefix}-vnet"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  # Never overlap with Azure health probe IP 168.63.129.16
  address_space = ["10.240.0.0/16"]
  tags          = var.tags
}

resource "azurerm_subnet" "backend" {
  count                = local.create_network ? 1 : 0
  name                 = "${var.prefix}-backend-snet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = ["10.240.1.0/24"]
}

# ---------------------------------------------------------------------------
# 2. Optional Standard Load Balancer (gated by enable_standard_lb)
#    Standard SKU is required for Load Balancer namespace metrics in Insights.
# ---------------------------------------------------------------------------

resource "azurerm_public_ip" "lb_frontend" {
  count               = local.create_lb ? 1 : 0
  name                = "${var.prefix}-lb-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_lb" "lab" {
  count               = local.create_lb ? 1 : 0
  name                = "${var.prefix}-std-lb"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                 = "public-frontend"
    public_ip_address_id = azurerm_public_ip.lb_frontend[0].id
  }
}

resource "azurerm_lb_backend_address_pool" "lab" {
  count           = local.create_lb ? 1 : 0
  name            = "${var.prefix}-backend-pool"
  loadbalancer_id = azurerm_lb.lab[0].id
}

resource "azurerm_lb_probe" "tcp" {
  count               = local.create_lb ? 1 : 0
  name                = "${var.prefix}-tcp-probe"
  loadbalancer_id     = azurerm_lb.lab[0].id
  protocol            = "Tcp"
  port                = var.probe_port
  interval_in_seconds = var.probe_interval_seconds
  number_of_probes    = var.probe_unhealthy_threshold
}

resource "azurerm_lb_rule" "http" {
  count                          = local.create_lb ? 1 : 0
  name                           = "${var.prefix}-http-rule"
  loadbalancer_id                = azurerm_lb.lab[0].id
  protocol                       = "Tcp"
  frontend_port                  = 80
  backend_port                   = var.probe_port
  frontend_ip_configuration_name = "public-frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.lab[0].id]
  probe_id                       = azurerm_lb_probe.tcp[0].id
}

# ---------------------------------------------------------------------------
# 3. Optional Log Analytics + Diagnostic Setting (gated by enable_diagnostic_setting)
#    Routes LoadBalancerHealthEvent (ALBHealthEvent table) and AllMetrics.
# ---------------------------------------------------------------------------

resource "azurerm_log_analytics_workspace" "lab" {
  count               = local.create_diagnostics ? 1 : 0
  name                = "${var.prefix}-law"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = var.tags
}

resource "azurerm_monitor_diagnostic_setting" "lb" {
  count                      = local.create_diagnostics ? 1 : 0
  name                       = "${var.prefix}-lb-diag"
  target_resource_id         = azurerm_lb.lab[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.lab[0].id

  enabled_log {
    category = "LoadBalancerHealthEvent"
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# ---------------------------------------------------------------------------
# 4. Optional Documented Metric Alerts (gated by enable_metric_alerts)
#    Per official Microsoft Learn docs:
#      - VipAvailability (Data Path Availability): Average, 5-min window
#      - DipAvailability (Health Probe Status): Average
#      - SnatConnectionCount (ConnectionState = Failed): Total > 0
# ---------------------------------------------------------------------------

resource "azurerm_monitor_metric_alert" "data_path_availability" {
  count               = local.create_alerts ? 1 : 0
  name                = "${var.prefix}-alert-vip-availability"
  resource_group_name = azurerm_resource_group.lab[0].name
  scopes              = [azurerm_lb.lab[0].id]
  description         = "Alert when Data Path Availability (Average over 5m) drops below 95%."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "VipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 95

    dimension {
      name     = "FrontendIPAddress"
      operator = "Include"
      values   = ["*"]
    }

    dimension {
      name     = "FrontendPort"
      operator = "Include"
      values   = ["*"]
    }
  }
}

resource "azurerm_monitor_metric_alert" "health_probe_status" {
  count               = local.create_alerts ? 1 : 0
  name                = "${var.prefix}-alert-dip-availability"
  resource_group_name = azurerm_resource_group.lab[0].name
  scopes              = [azurerm_lb.lab[0].id]
  description         = "Alert when Health Probe Status (Average over 5m) drops below 95%."
  severity            = 2
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "DipAvailability"
    aggregation      = "Average"
    operator         = "LessThan"
    threshold        = 95

    dimension {
      name     = "BackendIPAddress"
      operator = "Include"
      values   = ["*"]
    }

    dimension {
      name     = "BackendPort"
      operator = "Include"
      values   = ["*"]
    }
  }
}

resource "azurerm_monitor_metric_alert" "failed_snat_connections" {
  count               = local.create_alerts ? 1 : 0
  name                = "${var.prefix}-alert-snat-failed"
  resource_group_name = azurerm_resource_group.lab[0].name
  scopes              = [azurerm_lb.lab[0].id]
  description         = "Alert when failed outbound SNAT connections exceed 0."
  severity            = 1
  frequency           = "PT1M"
  window_size         = "PT5M"
  tags                = var.tags

  criteria {
    metric_namespace = "Microsoft.Network/loadBalancers"
    metric_name      = "SnatConnectionCount"
    aggregation      = "Total"
    operator         = "GreaterThan"
    threshold        = 0

    dimension {
      name     = "ConnectionState"
      operator = "Include"
      values   = ["Failed"]
    }

    dimension {
      name     = "BackendIPAddress"
      operator = "Include"
      values   = ["*"]
    }
  }
}
