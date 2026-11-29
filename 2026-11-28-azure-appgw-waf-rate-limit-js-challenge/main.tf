locals {
  vnet_cidr           = "10.60.0.0/16"
  appgw_subnet_cidr   = "10.60.1.0/24"
  backend_subnet_cidr = "10.60.2.0/24"
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = "${var.name_prefix}-vnet"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = [local.vnet_cidr]
  tags                = var.tags
}

resource "azurerm_subnet" "appgw" {
  name                 = "snet-appgw"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [local.appgw_subnet_cidr]
}

resource "azurerm_subnet" "backend" {
  name                 = "snet-backend"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [local.backend_subnet_cidr]
}

# WAF Policy (no extra cost on its own; included with WAF_v2 SKU)
# Uses OWASP 3.2 (latest WAF engine required for Rate Limit custom rules)
# and Microsoft_BotManagerRuleSet 1.1.
resource "azurerm_web_application_firewall_policy" "lab" {
  name                = "${var.name_prefix}-waf-policy"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  tags                = var.tags

  policy_settings {
    enabled                                   = true
    mode                                      = var.waf_mode
    request_body_check                        = true
    file_upload_limit_in_mb                   = 100
    max_request_body_size_in_kb               = 128
    js_challenge_cookie_expiration_in_minutes = var.js_challenge_cookie_expiration_in_minutes
  }

  # Custom Rule 1 (Priority 10): Rate Limit rule on /login grouped by ClientAddr
  custom_rules {
    name                 = "RateLimitLoginByClientIP"
    priority             = 10
    rule_type            = "RateLimitRule"
    rate_limit_duration  = var.rate_limit_duration
    rate_limit_threshold = var.rate_limit_threshold
    group_rate_limit_by  = "ClientAddr"
    action               = "Block"

    match_conditions {
      match_variables {
        variable_name = "RequestUri"
      }
      operator           = "BeginsWith"
      negation_condition = false
      match_values       = ["/login"]
      transforms         = ["Lowercase"]
    }
  }

  # Custom Rule 2 (Priority 20): JavaScript Challenge (Preview) on browser-facing /portal
  # Note: JSChallenge is only supported on MatchRule (not RateLimitRule) during preview,
  # and should NOT be applied to AJAX or API endpoints.
  custom_rules {
    name      = "JSChallengePortalPage"
    priority  = 20
    rule_type = "MatchRule"
    action    = "JSChallenge"

    match_conditions {
      match_variables {
        variable_name = "RequestUri"
      }
      operator           = "BeginsWith"
      negation_condition = false
      match_values       = ["/portal"]
      transforms         = ["Lowercase"]
    }
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }

    managed_rule_set {
      type    = "Microsoft_BotManagerRuleSet"
      version = "1.1"
    }
  }
}

# Simple free-tier lab backend (created only when deploy_application_gateway = true)
resource "azurerm_service_plan" "lab_backend" {
  count               = var.deploy_application_gateway ? 1 : 0
  name                = "${var.name_prefix}-asp"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  os_type             = "Linux"
  sku_name            = "F1"
  tags                = var.tags
}

resource "azurerm_linux_web_app" "lab_backend" {
  count               = var.deploy_application_gateway ? 1 : 0
  name                = "${var.name_prefix}-backend-app"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  service_plan_id     = azurerm_service_plan.lab_backend[0].id
  tags                = var.tags

  site_config {
    always_on = false
  }
}

# Billable resources below — gated behind var.deploy_application_gateway (default: false)
resource "azurerm_public_ip" "appgw" {
  count               = var.deploy_application_gateway ? 1 : 0
  name                = "${var.name_prefix}-appgw-pip"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_log_analytics_workspace" "lab" {
  count               = var.deploy_application_gateway ? 1 : 0
  name                = "${var.name_prefix}-law"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_application_gateway" "lab" {
  count               = var.deploy_application_gateway ? 1 : 0
  name                = "${var.name_prefix}-appgw"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  firewall_policy_id  = azurerm_web_application_firewall_policy.lab.id
  tags                = var.tags

  sku {
    name = "WAF_v2"
    tier = "WAF_v2"
  }

  autoscale_configuration {
    min_capacity = 0
    max_capacity = 2
  }

  gateway_ip_configuration {
    name      = "appgw-ip-config"
    subnet_id = azurerm_subnet.appgw.id
  }

  frontend_port {
    name = "http-port-80"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "appgw-frontend-ip"
    public_ip_address_id = azurerm_public_ip.appgw[0].id
  }

  backend_address_pool {
    name  = "lab-backend-pool"
    fqdns = [azurerm_linux_web_app.lab_backend[0].default_hostname]
  }

  backend_http_settings {
    name                                = "lab-http-settings"
    cookie_based_affinity               = "Disabled"
    port                                = 80
    protocol                            = "Http"
    request_timeout                     = 30
    pick_host_name_from_backend_address = true
  }

  http_listener {
    name                           = "lab-http-listener"
    frontend_ip_configuration_name = "appgw-frontend-ip"
    frontend_port_name             = "http-port-80"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "lab-routing-rule"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "lab-http-listener"
    backend_address_pool_name  = "lab-backend-pool"
    backend_http_settings_name = "lab-http-settings"
  }
}

resource "azurerm_monitor_diagnostic_setting" "appgw_waf_logs" {
  count                      = var.deploy_application_gateway ? 1 : 0
  name                       = "appgw-waf-diagnostics"
  target_resource_id         = azurerm_application_gateway.lab[0].id
  log_analytics_workspace_id = azurerm_log_analytics_workspace.lab[0].id

  enabled_log {
    category = "ApplicationGatewayAccessLog"
  }

  enabled_log {
    category = "ApplicationGatewayFirewallLog"
  }
}
