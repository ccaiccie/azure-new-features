locals {
  create_network = var.enable_lab_network
  create_gateway = var.enable_lab_network && var.enable_app_gateway

  frontend_port_name      = "${var.prefix}-feport-80"
  frontend_ip_config_name = "${var.prefix}-feip"
  gateway_ip_config_name  = "${var.prefix}-gwip"
  backend_pool_name       = "${var.prefix}-bepool-default"
  backend_pool_articles   = "${var.prefix}-bepool-articles"
  http_setting_name       = "${var.prefix}-be-http"
  listener_name           = "${var.prefix}-listener-http"
  routing_rule_name       = "${var.prefix}-rule-main"
  url_path_map_name       = "${var.prefix}-pathmap"
  rewrite_rule_set_name   = "${var.prefix}-rewrite-set"
}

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
  address_space       = [var.vnet_address_space]
  tags                = var.tags
}

resource "azurerm_subnet" "appgw" {
  count                = local.create_network ? 1 : 0
  name                 = "${var.prefix}-appgw-snet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.appgw_subnet_prefix]
}

resource "azurerm_public_ip" "appgw" {
  count               = local.create_network ? 1 : 0
  name                = "${var.prefix}-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_application_gateway" "lab" {
  count               = local.create_gateway ? 1 : 0
  name                = "${var.prefix}-agw"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags

  sku {
    name     = var.sku_name
    tier     = var.sku_tier
    capacity = 1
  }

  gateway_ip_configuration {
    name      = local.gateway_ip_config_name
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
    name  = local.backend_pool_name
    fqdns = [var.backend_fqdn]
  }

  backend_address_pool {
    name  = local.backend_pool_articles
    fqdns = [var.backend_fqdn]
  }

  backend_http_settings {
    name                  = local.http_setting_name
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = local.listener_name
    frontend_ip_configuration_name = local.frontend_ip_config_name
    frontend_port_name             = local.frontend_port_name
    protocol                       = "Http"
  }

  rewrite_rule_set {
    name = local.rewrite_rule_set_name

    # Rule 1 (sequence 100): Add security response headers and strip Server header
    rewrite_rule {
      name          = "add-security-headers"
      rule_sequence = 100

      response_header_configuration {
        header_name  = "Strict-Transport-Security"
        header_value = "max-age=31536000; includeSubDomains"
      }

      response_header_configuration {
        header_name  = "X-Content-Type-Options"
        header_value = "nosniff"
      }

      # Empty header_value deletes the response header
      response_header_configuration {
        header_name  = "Server"
        header_value = ""
      }
    }

    # Rule 2 (sequence 110): Remove port info from X-Forwarded-For using server variable
    rewrite_rule {
      name          = "strip-xff-port"
      rule_sequence = 110

      request_header_configuration {
        header_name  = "X-Forwarded-For"
        header_value = "{var_add_x_forwarded_for_proxy}"
      }
    }

    # Rule 3 (sequence 120): Conditional URL path and query-string rewrite
    rewrite_rule {
      name          = "rewrite-article-url"
      rule_sequence = 120

      condition {
        variable    = "var_uri_path"
        pattern     = ".*article/(.*)/(.*)"
        ignore_case = true
        negate      = false
      }

      url {
        path         = "/article.aspx"
        query_string = "id={var_uri_path_1}&title={var_uri_path_2}"
        # Re-evaluate path map is only permitted on path-based routing rules
        reroute = var.enable_path_based_reroute
      }
    }
  }

  dynamic "url_path_map" {
    for_each = var.enable_path_based_reroute ? [1] : []
    content {
      name                               = local.url_path_map_name
      default_backend_address_pool_name  = local.backend_pool_name
      default_backend_http_settings_name = local.http_setting_name
      default_rewrite_rule_set_name      = local.rewrite_rule_set_name

      path_rule {
        name                       = "articles-path"
        paths                      = ["/article*"]
        backend_address_pool_name  = local.backend_pool_articles
        backend_http_settings_name = local.http_setting_name
        rewrite_rule_set_name      = local.rewrite_rule_set_name
      }
    }
  }

  request_routing_rule {
    name                       = local.routing_rule_name
    priority                   = 100
    rule_type                  = var.enable_path_based_reroute ? "PathBasedRouting" : "Basic"
    http_listener_name         = local.listener_name
    backend_address_pool_name  = var.enable_path_based_reroute ? null : local.backend_pool_name
    backend_http_settings_name = var.enable_path_based_reroute ? null : local.http_setting_name
    rewrite_rule_set_name      = var.enable_path_based_reroute ? null : local.rewrite_rule_set_name
    url_path_map_name          = var.enable_path_based_reroute ? local.url_path_map_name : null
  }
}
