# Safe-by-default Azure Application Gateway WAF exclusions and tuning lab.
# Every enable_* flag defaults to false so `terraform apply` creates ZERO
# resources unless a student explicitly opts in.

resource "azurerm_resource_group" "lab" {
  count    = var.enable_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location

  tags = {
    purpose = "azure-waf-exclusions-tuning-lab"
  }
}

resource "azurerm_web_application_firewall_policy" "lab" {
  count               = var.enable_resource_group && var.enable_waf_policy ? 1 : 0
  name                = var.waf_policy_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location

  policy_settings {
    enabled                          = true
    mode                             = var.waf_mode
    request_body_check               = true
    request_body_enforcement         = true
    request_body_inspect_limit_in_kb = var.request_body_inspect_limit_in_kb
    max_request_body_size_in_kb      = var.max_request_body_size_in_kb
    file_upload_enforcement          = true
    file_upload_limit_in_mb          = var.file_upload_limit_in_mb

    dynamic "log_scrubbing" {
      for_each = var.enable_log_scrubbing ? [1] : []
      content {
        enabled = true

        rule {
          enabled                 = true
          match_variable          = "RequestHeaderNames"
          selector_match_operator = "Equals"
          selector                = "Authorization"
        }

        rule {
          enabled                 = true
          match_variable          = "RequestJSONArgNames"
          selector_match_operator = "Equals"
          selector                = "password"
        }

        rule {
          enabled                 = true
          match_variable          = "RequestIPAddress"
          selector_match_operator = "EqualsAny"
        }
      }
    }
  }

  managed_rules {
    # Narrow per-rule exclusion example (recommended over broad global exclusions).
    dynamic "exclusion" {
      for_each = var.enable_exclusions ? [1] : []
      content {
        match_variable          = "RequestArgValues"
        selector_match_operator = "Equals"
        selector                = "search_filter"

        excluded_rule_set {
          type    = var.managed_rule_set_type
          version = var.managed_rule_set_version

          rule_group {
            rule_group_name = "SQLI"
            excluded_rules  = ["942430"]
          }
        }
      }
    }

    # Global exclusion example for a known authentication token header (narrow exact selector).
    dynamic "exclusion" {
      for_each = var.enable_exclusions ? [1] : []
      content {
        match_variable          = "RequestHeaderValues"
        selector_match_operator = "Equals"
        selector                = "X-Example-Auth-Token"
      }
    }

    managed_rule_set {
      type    = var.managed_rule_set_type
      version = var.managed_rule_set_version

      # Example single-rule override: keep the rest of SQLI enabled, set one noisy rule to Log.
      dynamic "rule_group_override" {
        for_each = var.enable_rule_overrides ? [1] : []
        content {
          rule_group_name = "SQLI"

          rule {
            id      = "942430"
            enabled = true
            action  = "Log"
          }
        }
      }
    }
  }

  tags = {
    purpose = "azure-waf-exclusions-tuning-lab"
  }
}

# ---------------------------------------------------------------------------
# Optional BILLABLE WAF_v2 Application Gateway (disabled by default).
# A WAF policy only inspects traffic when attached to a WAF_v2 Application
# Gateway, which bills per gateway-hour and per capacity unit-hour.
# ---------------------------------------------------------------------------

resource "azurerm_virtual_network" "lab" {
  count               = var.enable_resource_group && var.enable_waf_policy && var.enable_app_gateway ? 1 : 0
  name                = "vnet-waf-tuning-lab-001"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  address_space       = ["10.240.0.0/16"]
}

resource "azurerm_subnet" "appgw" {
  count                = var.enable_resource_group && var.enable_waf_policy && var.enable_app_gateway ? 1 : 0
  name                 = "snet-appgw-waf-001"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = ["10.240.1.0/24"]
}

resource "azurerm_public_ip" "appgw" {
  count               = var.enable_resource_group && var.enable_waf_policy && var.enable_app_gateway ? 1 : 0
  name                = "pip-appgw-waf-tuning-001"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_application_gateway" "lab" {
  count               = var.enable_resource_group && var.enable_waf_policy && var.enable_app_gateway ? 1 : 0
  name                = var.app_gateway_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  firewall_policy_id  = azurerm_web_application_firewall_policy.lab[0].id

  sku {
    name     = "WAF_v2"
    tier     = "WAF_v2"
    capacity = 1
  }

  gateway_ip_configuration {
    name      = "appgw-ip-config"
    subnet_id = azurerm_subnet.appgw[0].id
  }

  frontend_port {
    name = "port-http-80"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "appgw-frontend-ip"
    public_ip_address_id = azurerm_public_ip.appgw[0].id
  }

  backend_address_pool {
    name = "pool-example-backend"
  }

  backend_http_settings {
    name                  = "http-settings-example"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = "listener-http-80"
    frontend_ip_configuration_name = "appgw-frontend-ip"
    frontend_port_name             = "port-http-80"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "rule-basic-http"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "listener-http-80"
    backend_address_pool_name  = "pool-example-backend"
    backend_http_settings_name = "http-settings-example"
  }
}
