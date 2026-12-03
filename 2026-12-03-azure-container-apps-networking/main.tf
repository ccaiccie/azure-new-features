locals {
  create_rg          = var.enable_resource_group
  create_vnet        = var.enable_resource_group && var.enable_vnet
  create_environment = local.create_vnet && var.enable_environment
  create_app         = local.create_environment && var.enable_container_app
  create_firewall    = local.create_vnet && var.enable_firewall
  create_app_gateway = local.create_vnet && var.enable_app_gateway
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_vnet ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
}

# Dedicated infrastructure subnet delegated to Microsoft.App/environments
# (Required for Workload profiles environments; do NOT delegate for legacy Consumption-only)
resource "azurerm_subnet" "infrastructure" {
  count                = local.create_vnet ? 1 : 0
  name                 = "infrastructure-subnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.infrastructure_subnet_prefix]

  delegation {
    name = "aca-env-delegation"
    service_delegation {
      name = "Microsoft.App/environments"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/join/action"
      ]
    }
  }
}

resource "azurerm_log_analytics_workspace" "lab" {
  count               = local.create_environment ? 1 : 0
  name                = "law-${var.environment_name}"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_container_app_environment" "lab" {
  count                          = local.create_environment ? 1 : 0
  name                           = var.environment_name
  location                       = azurerm_resource_group.lab[0].location
  resource_group_name            = azurerm_resource_group.lab[0].name
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.lab[0].id
  infrastructure_subnet_id       = azurerm_subnet.infrastructure[0].id
  internal_load_balancer_enabled = var.internal_only

  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }
}

resource "azurerm_container_app" "lab" {
  count                        = local.create_app ? 1 : 0
  name                         = var.container_app_name
  container_app_environment_id = azurerm_container_app_environment.lab[0].id
  resource_group_name          = azurerm_resource_group.lab[0].name
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"

  template {
    container {
      name   = "quickstart"
      image  = "mcr.microsoft.com/k8se/quickstart:latest"
      cpu    = 0.25
      memory = "0.5Gi"
    }
  }

  ingress {
    external_enabled = true
    target_port      = 80
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}

# ---------------------------------------------------------------------------
# Optional: Azure Firewall + User-Defined Route (billable; default disabled)
# ---------------------------------------------------------------------------

resource "azurerm_subnet" "firewall" {
  count                = local.create_firewall ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.firewall_subnet_prefix]
}

resource "azurerm_public_ip" "firewall" {
  count               = local.create_firewall ? 1 : 0
  name                = "pip-afw-aca-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_firewall" "lab" {
  count               = local.create_firewall ? 1 : 0
  name                = "afw-aca-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Standard"

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.firewall[0].id
    public_ip_address_id = azurerm_public_ip.firewall[0].id
  }
}

resource "azurerm_route_table" "egress" {
  count               = local.create_firewall ? 1 : 0
  name                = "rt-aca-egress"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  route {
    name                   = "default-to-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.lab[0].ip_configuration[0].private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "infrastructure" {
  count          = local.create_firewall ? 1 : 0
  subnet_id      = azurerm_subnet.infrastructure[0].id
  route_table_id = azurerm_route_table.egress[0].id
}

# ---------------------------------------------------------------------------
# Optional: Application Gateway WAF_v2 (billable; default disabled)
# ---------------------------------------------------------------------------

resource "azurerm_subnet" "app_gateway" {
  count                = local.create_app_gateway ? 1 : 0
  name                 = "appgw-subnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.app_gateway_subnet_prefix]
}

resource "azurerm_public_ip" "app_gateway" {
  count               = local.create_app_gateway ? 1 : 0
  name                = "pip-appgw-aca-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_web_application_firewall_policy" "lab" {
  count               = local.create_app_gateway ? 1 : 0
  name                = "wafpol-aca-lab"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location

  policy_settings {
    enabled = true
    mode    = "Prevention"
  }

  managed_rules {
    managed_rule_set {
      type    = "OWASP"
      version = "3.2"
    }
  }
}

resource "azurerm_application_gateway" "lab" {
  count               = local.create_app_gateway ? 1 : 0
  name                = "appgw-aca-lab"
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
    subnet_id = azurerm_subnet.app_gateway[0].id
  }

  frontend_port {
    name = "http-port"
    port = 80
  }

  frontend_ip_configuration {
    name                 = "appgw-frontend-ip"
    public_ip_address_id = azurerm_public_ip.app_gateway[0].id
  }

  backend_address_pool {
    name = "aca-backend-pool"
  }

  backend_http_settings {
    name                  = "aca-http-settings"
    cookie_based_affinity = "Disabled"
    port                  = 80
    protocol              = "Http"
    request_timeout       = 30
  }

  http_listener {
    name                           = "http-listener"
    frontend_ip_configuration_name = "appgw-frontend-ip"
    frontend_port_name             = "http-port"
    protocol                       = "Http"
  }

  request_routing_rule {
    name                       = "basic-routing-rule"
    priority                   = 100
    rule_type                  = "Basic"
    http_listener_name         = "http-listener"
    backend_address_pool_name  = "aca-backend-pool"
    backend_http_settings_name = "aca-http-settings"
  }
}
