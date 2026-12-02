locals {
  zero_cost_mode = !(
    var.enable_resource_group ||
    var.enable_arc_private_link_scope ||
    var.enable_policy_assignment
  )

  enabled_components = compact([
    var.enable_resource_group ? "resource_group" : "",
    var.enable_arc_private_link_scope ? "arc_private_link_scope" : "",
    var.enable_policy_assignment ? "subscription_policy_assignment" : "",
  ])

  # Documented source-cloud to Azure region mapping examples from Microsoft Learn
  region_mapping_examples = {
    aws_us_east_1    = "EastUS"
    aws_eu_west_1    = "West Europe"
    aws_eu_west_2    = "UK South"
    gcp_us_central1  = "EastUS"
    gcp_europe_west1 = "West Europe"
  }
}

resource "azurerm_resource_group" "arc_lab" {
  count    = var.enable_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Azure Arc Private Link Scope (opt-in only).
# Per the official Tech Community post, the coming-soon Network Security Perimeter
# onboarding option for Arc servers requires Public endpoint connectivity and an
# Azure Arc Private Link Scope resource, distinct from Private endpoint connectivity.
resource "azurerm_arc_private_link_scope" "arc_scope" {
  count                         = var.enable_resource_group && var.enable_arc_private_link_scope ? 1 : 0
  name                          = var.arc_private_link_scope_name
  resource_group_name           = azurerm_resource_group.arc_lab[0].name
  location                      = azurerm_resource_group.arc_lab[0].location
  public_network_access_enabled = var.arc_pls_public_network_access_enabled
  tags                          = var.tags
}

# Subscription-scope Azure Policy assignment (opt-in only).
# Mirrors how the multicloud connector Security Baselines preview assigns selected
# audit baselines at the connector's subscription scope for Machine Configuration.
resource "azurerm_subscription_policy_assignment" "baseline_audit" {
  count                = var.enable_policy_assignment && var.subscription_id != "" && var.policy_definition_id != "" ? 1 : 0
  name                 = var.policy_assignment_name
  subscription_id      = "/subscriptions/${var.subscription_id}"
  policy_definition_id = var.policy_definition_id
  location             = var.location
  display_name         = "Azure Arc Multicloud Security Baseline Audit (Lab)"
  description          = "Opt-in subscription-scope audit policy assignment for Arc-enabled servers."
  enforce              = false

  identity {
    type = "SystemAssigned"
  }
}
