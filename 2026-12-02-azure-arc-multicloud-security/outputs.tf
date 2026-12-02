output "safe_by_default_status" {
  description = "Indicates whether all billable or mutable opt-in flags are disabled."
  value       = local.zero_cost_mode ? "SAFE_ZERO_RESOURCES (all enable_* flags are false)" : "OPT_IN_ENABLED"
}

output "enabled_components" {
  description = "List of components currently enabled by opt-in flags."
  value       = local.enabled_components
}

output "resource_group_name" {
  description = "Created resource group name when enable_resource_group is true, otherwise null."
  value       = length(azurerm_resource_group.arc_lab) > 0 ? azurerm_resource_group.arc_lab[0].name : null
}

output "arc_private_link_scope_id" {
  description = "Created Azure Arc Private Link Scope ID when enabled, otherwise null."
  value       = length(azurerm_arc_private_link_scope.arc_scope) > 0 ? azurerm_arc_private_link_scope.arc_scope[0].id : null
}

output "policy_assignment_id" {
  description = "Created subscription policy assignment ID when enabled, otherwise null."
  value       = length(azurerm_subscription_policy_assignment.baseline_audit) > 0 ? azurerm_subscription_policy_assignment.baseline_audit[0].id : null
}

output "documented_region_mapping_examples" {
  description = "Sample AWS and GCP region mappings to Azure regions per Microsoft Learn."
  value       = local.region_mapping_examples
}
