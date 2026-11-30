output "lab_safety_status" {
  description = "Confirms whether the lab is in safe no-op mode (zero billable resources) or opt-in deployment mode."
  value = local.any_resource_enabled ? (
    "OPT-IN ACTIVE: Billable Azure resources are enabled. Run terraform destroy when finished."
    ) : (
    "SAFE NO-OP MODE: All enable_* flags are false. Zero billable resources created."
  )
}

output "resource_group_name" {
  description = "Name of the opt-in resource group, or null when safe mode is active."
  value       = local.any_resource_enabled ? azurerm_resource_group.lab[0].name : null
}

output "firewall_name" {
  description = "Name of the opt-in Azure Firewall, or null when enable_lab_network is false."
  value       = var.enable_lab_network ? azurerm_firewall.lab[0].name : null
}

output "log_analytics_workspace_name" {
  description = "Name of the opt-in Log Analytics workspace, or null when disabled."
  value       = var.enable_log_analytics_workspace ? azurerm_log_analytics_workspace.lab[0].name : null
}

output "structured_diagnostic_setting_name" {
  description = "Name of the resource-specific diagnostic setting, or null when disabled."
  value       = local.create_structured_diag ? azurerm_monitor_diagnostic_setting.structured_logs[0].name : null
}

output "selected_structured_categories" {
  description = "Official resource-specific log categories configured in variables.tf."
  value       = var.structured_log_categories
}
