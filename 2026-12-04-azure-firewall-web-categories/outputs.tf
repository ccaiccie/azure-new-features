output "resource_group_name" {
  description = "Resource group name when enable_resource_group is true."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "firewall_policy_id" {
  description = "Azure Firewall Premium policy ID when enable_firewall_policy is true."
  value       = try(azurerm_firewall_policy.premium[0].id, null)
}

output "rule_collection_group_id" {
  description = "Rule Collection Group ID when enable_rule_collection_group is true."
  value       = try(azurerm_firewall_policy_rule_collection_group.web_categories[0].id, null)
}

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID when enable_log_analytics is true."
  value       = try(azurerm_log_analytics_workspace.lab[0].id, null)
}

output "firewall_id" {
  description = "Azure Firewall Premium instance ID when enable_firewall_instance is true."
  value       = try(azurerm_firewall.premium[0].id, null)
}
