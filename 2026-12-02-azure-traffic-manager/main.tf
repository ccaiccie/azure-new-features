locals {
  create_rg       = var.enable_resource_group
  create_profile  = var.enable_resource_group && var.enable_traffic_manager_profile
  create_external = local.create_profile && var.enable_external_endpoints
  create_nested   = local.create_profile && var.enable_nested_profile
}

resource "azurerm_resource_group" "tm" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.resource_group_location
  tags     = var.tags
}

resource "azurerm_traffic_manager_profile" "primary" {
  count                  = local.create_profile ? 1 : 0
  name                   = var.profile_name
  resource_group_name    = azurerm_resource_group.tm[0].name
  traffic_routing_method = var.traffic_routing_method
  profile_status         = "Enabled"
  tags                   = var.tags

  dns_config {
    relative_name = var.dns_relative_name
    ttl           = var.dns_ttl
  }

  monitor_config {
    protocol                     = var.monitor_protocol
    port                         = var.monitor_port
    path                         = var.monitor_protocol == "TCP" ? null : var.monitor_path
    interval_in_seconds          = var.monitor_interval_in_seconds
    timeout_in_seconds           = var.monitor_timeout_in_seconds
    tolerated_number_of_failures = var.monitor_tolerated_failures
    expected_status_code_ranges  = var.monitor_protocol == "TCP" ? [] : ["200-200"]

    dynamic "custom_header" {
      for_each = var.monitor_protocol == "TCP" ? [] : [1]
      content {
        name  = "X-Health-Probe"
        value = "AzureTrafficManager"
      }
    }
  }
}

resource "azurerm_traffic_manager_external_endpoint" "primary" {
  count      = local.create_external ? 1 : 0
  name       = "ep-primary-external"
  profile_id = azurerm_traffic_manager_profile.primary[0].id
  target     = var.primary_external_target
  priority   = 1
  weight     = 100
  enabled    = true
}

resource "azurerm_traffic_manager_external_endpoint" "secondary" {
  count      = local.create_external ? 1 : 0
  name       = "ep-secondary-external"
  profile_id = azurerm_traffic_manager_profile.primary[0].id
  target     = var.secondary_external_target
  priority   = 2
  weight     = 50
  enabled    = true
}

# Optional nested child profile demonstrating parent/child composition
resource "azurerm_traffic_manager_profile" "child" {
  count                  = local.create_nested ? 1 : 0
  name                   = var.child_profile_name
  resource_group_name    = azurerm_resource_group.tm[0].name
  traffic_routing_method = "Weighted"
  profile_status         = "Enabled"
  tags                   = var.tags

  dns_config {
    relative_name = var.child_dns_relative_name
    ttl           = var.dns_ttl
  }

  monitor_config {
    protocol                     = var.monitor_protocol
    port                         = var.monitor_port
    path                         = var.monitor_protocol == "TCP" ? null : var.monitor_path
    interval_in_seconds          = var.monitor_interval_in_seconds
    timeout_in_seconds           = var.monitor_timeout_in_seconds
    tolerated_number_of_failures = var.monitor_tolerated_failures
  }
}

resource "azurerm_traffic_manager_nested_endpoint" "child_link" {
  count                   = local.create_nested ? 1 : 0
  name                    = "ep-nested-child"
  profile_id              = azurerm_traffic_manager_profile.primary[0].id
  target_resource_id      = azurerm_traffic_manager_profile.child[0].id
  endpoint_location       = var.resource_group_location
  priority                = 3
  weight                  = 10
  minimum_child_endpoints = var.min_child_endpoints
  enabled                 = true
}
