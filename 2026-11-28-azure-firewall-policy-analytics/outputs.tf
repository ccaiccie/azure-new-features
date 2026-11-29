output "resource_group_name" {
  description = "Resource group containing the lab."
  value       = azurerm_resource_group.lab.name
}

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID (must match Diagnostic settings and Policy Analytics)."
  value       = azurerm_log_analytics_workspace.lab.id
}

output "firewall_policy_id" {
  description = "Azure Firewall Policy resource ID."
  value       = azurerm_firewall_policy.lab.id
}

output "policy_analytics_enabled" {
  description = "Whether Policy Analytics is currently enabled in Terraform."
  value       = var.enable_policy_analytics
}

output "azure_firewall_id" {
  description = "Azure Firewall resource ID (null when enable_azure_firewall is false)."
  value       = var.enable_azure_firewall ? azurerm_firewall.lab[0].id : null
}
