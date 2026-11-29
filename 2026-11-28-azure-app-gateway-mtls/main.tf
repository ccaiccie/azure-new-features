locals {
  is_strict = var.client_authentication_mode == "Strict"
}

resource "azurerm_resource_group" "lab" {
  count    = var.enable_application_gateway ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "lab" {
  count               = var.enable_application_gateway ? 1 : 0
  name                = "${var.prefix}-vnet"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.20.0.0/16"]
}

resource "azurerm_subnet" "appgw" {
  count                = var.enable_application_gateway ? 1 : 0
  name                 = "appgw-subnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = ["10.20.1.0/24"]
}

resource "azurerm_public_ip" "appgw" {
  count               = var.enable_application_gateway ? 1 : 0
  name                = "${var.prefix}-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_application_gateway" "mtls" {
  count               = var.enable_application_gateway ? 1 : 0
  name                = "${var.prefix}-appgw"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  sku {
    name     = var.sku_name
    tier     = var.sku_name
    capacity = var.capacity
  }

  gateway_ip_configuration {
    name      = "appgw-ip-config"
    subnet_id = azurerm_subnet.appgw[0].id
  }

  frontend_port {
    name = "https-443"
    port = 443
  }

  frontend_ip_configuration {
    name                 = "public-frontend-ip"
    public_ip_address_id = azurerm_public_ip.appgw[0].id
  }

  ssl_certificate {
    name     = "listener-server-cert"
    data     = filebase64(var.server_pfx_path)
    password = var.server_pfx_password
  }

  dynamic "trusted_client_certificate" {
    for_each = local.is_strict ? [1] : []
    content {
      name = "trusted-client-ca-chain"
      data = filebase64(var.trusted_client_ca_pem_path)
    }
  }

  ssl_policy {
    policy_type = "Predefined"
    policy_name = "AppGwSslPolicy20220101"
  }

  ssl_profile {
    name                                 = "mtls-ssl-profile"
    client_authentication_mode           = var.client_authentication_mode
    trusted_client_certificate_names     = local.is_strict ? ["trusted-client-ca-chain"] : null
    verify_client_certificate_issuer_dn  = local.is_strict ? var.verify_client_certificate_issuer_dn : false
    verify_client_certificate_revocation = local.is_strict ? var.verify_client_certificate_revocation : null

    ssl_policy {
      policy_type = "Predefined"
      policy_name = "AppGwSslPolicy20220101"
    }
  }

  http_listener {
    name                           = "mtls-https-listener"
    frontend_ip_configuration_name = "public-frontend-ip"
    frontend_port_name             = "https-443"
    protocol                       = "Https"
    ssl_certificate_name           = "listener-server-cert"
    ssl_profile_name               = "mtls-ssl-profile"
  }

  backend_address_pool {
    name  = "demo-backend-pool"
    fqdns = [var.backend_fqdn]
  }

  backend_http_settings {
    name                                = "demo-backend-https"
    cookie_based_affinity               = "Disabled"
    port                                = 443
    protocol                            = "Https"
    request_timeout                     = 30
    pick_host_name_from_backend_address = true
  }

  rewrite_rule_set {
    name = "forward-client-cert-headers"

    rewrite_rule {
      name          = "add-mtls-server-vars"
      rule_sequence = 100

      request_header_configuration {
        header_name  = "X-Client-Cert-Verify"
        header_value = "{var_client_certificate_verification}"
      }

      request_header_configuration {
        header_name  = "X-Client-Cert-Subject"
        header_value = "{var_client_certificate_subject}"
      }

      request_header_configuration {
        header_name  = "X-Client-Cert-Issuer"
        header_value = "{var_client_certificate_issuer}"
      }
    }
  }

  request_routing_rule {
    name                       = "mtls-routing-rule"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "mtls-https-listener"
    backend_address_pool_name  = "demo-backend-pool"
    backend_http_settings_name = "demo-backend-https"
    rewrite_rule_set_name      = "forward-client-cert-headers"
  }
}
