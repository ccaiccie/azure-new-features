# Safe-by-default Azure Front Door Standard/Premium lab skeleton.
# With default variables (enable_front_door_profile = false and
# enable_front_door_endpoint = false), terraform plan / apply creates
# ZERO billable Azure resources.

locals {
  create_profile  = var.enable_front_door_profile
  create_endpoint = var.enable_front_door_profile && var.enable_front_door_endpoint
  create_waf      = var.enable_front_door_profile && var.enable_front_door_endpoint && var.enable_waf_policy
}

# 1. Resource Group (only created when profile creation is explicitly enabled)
resource "azurerm_resource_group" "lab" {
  count    = local.create_profile ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# 2. Control Plane: Azure Front Door Profile (Standard or Premium)
resource "azurerm_cdn_frontdoor_profile" "lab" {
  count                    = local.create_profile ? 1 : 0
  name                     = var.profile_name
  resource_group_name      = azurerm_resource_group.lab[0].name
  sku_name                 = var.front_door_sku_name
  response_timeout_seconds = 60
  tags                     = var.tags
}

# 3. Control Plane: Front Door Endpoint (<endpoint_name>-<hash>.z01.azurefd.net)
resource "azurerm_cdn_frontdoor_endpoint" "lab" {
  count                    = local.create_endpoint ? 1 : 0
  name                     = var.endpoint_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.lab[0].id
  tags                     = var.tags
}

# 4. Data Plane: Origin Group with official HEAD 200 OK health probes & sampled latency
resource "azurerm_cdn_frontdoor_origin_group" "lab" {
  count                    = local.create_profile ? 1 : 0
  name                     = var.origin_group_name
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.lab[0].id
  session_affinity_enabled = false

  load_balancing {
    additional_latency_in_milliseconds = 0
    sample_size                        = 4
    successful_samples_required        = 3
  }

  health_probe {
    protocol            = "Https"
    interval_in_seconds = var.health_probe_interval_seconds
    request_type        = "HEAD"
    path                = var.health_probe_path
  }
}

# 5a. Data Plane: Origin A skeleton (e.g., East US)
resource "azurerm_cdn_frontdoor_origin" "primary" {
  count                          = local.create_profile ? 1 : 0
  name                           = "origin-a-eastus"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.lab[0].id
  enabled                        = true
  certificate_name_check_enabled = true
  host_name                      = var.origin_primary_host_name
  origin_host_header             = var.origin_primary_host_name
  http_port                      = 80
  https_port                     = 443
  priority                       = 1
  weight                         = 1000
}

# 5b. Data Plane: Origin B skeleton (e.g., West Europe)
resource "azurerm_cdn_frontdoor_origin" "secondary" {
  count                          = local.create_profile ? 1 : 0
  name                           = "origin-b-westeurope"
  cdn_frontdoor_origin_group_id  = azurerm_cdn_frontdoor_origin_group.lab[0].id
  enabled                        = true
  certificate_name_check_enabled = true
  host_name                      = var.origin_secondary_host_name
  origin_host_header             = var.origin_secondary_host_name
  http_port                      = 80
  https_port                     = 443
  priority                       = 1
  weight                         = 1000
}

# 6. Control Plane: Front Door Route (caching omitted / disabled by default; HTTPS redirect on)
resource "azurerm_cdn_frontdoor_route" "lab" {
  count                         = local.create_endpoint ? 1 : 0
  name                          = "route-default-web"
  cdn_frontdoor_endpoint_id     = azurerm_cdn_frontdoor_endpoint.lab[0].id
  cdn_frontdoor_origin_group_id = azurerm_cdn_frontdoor_origin_group.lab[0].id
  cdn_frontdoor_origin_ids = [
    azurerm_cdn_frontdoor_origin.primary[0].id,
    azurerm_cdn_frontdoor_origin.secondary[0].id,
  ]

  enabled                = true
  forwarding_protocol    = "HttpsOnly"
  https_redirect_enabled = true
  patterns_to_match      = ["/*"]
  supported_protocols    = ["Http", "Https"]
  link_to_default_domain = true
}

# 7. Optional Security: WAF Policy (starts in Detection mode per rollout best practice)
resource "azurerm_cdn_frontdoor_firewall_policy" "lab" {
  count               = local.create_waf ? 1 : 0
  name                = "wafafddeepdivelab"
  resource_group_name = azurerm_resource_group.lab[0].name
  sku_name            = var.front_door_sku_name
  enabled             = true
  mode                = "Detection"

  custom_rule {
    name                           = "RateLimitDefault"
    enabled                        = true
    priority                       = 100
    rate_limit_duration_in_minutes = 1
    rate_limit_threshold           = 100
    type                           = "RateLimitRule"
    action                         = "Log"

    match_condition {
      match_variable     = "RequestUri"
      operator           = "Contains"
      negation_condition = false
      match_values       = ["/"]
    }
  }

  tags = var.tags
}

resource "azurerm_cdn_frontdoor_security_policy" "lab" {
  count                    = local.create_waf ? 1 : 0
  name                     = "secpol-afd-deepdive-lab"
  cdn_frontdoor_profile_id = azurerm_cdn_frontdoor_profile.lab[0].id

  security_policies {
    firewall {
      cdn_frontdoor_firewall_policy_id = azurerm_cdn_frontdoor_firewall_policy.lab[0].id

      association {
        domain {
          cdn_frontdoor_domain_id = azurerm_cdn_frontdoor_endpoint.lab[0].id
        }
        patterns_to_match = ["/*"]
      }
    }
  }
}
