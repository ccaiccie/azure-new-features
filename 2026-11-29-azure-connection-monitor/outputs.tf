output "lab_deployed" {
  description = "Shows whether network and Connection Monitor resources are currently enabled."
  value = {
    enable_network            = var.enable_network
    enable_connection_monitor = var.enable_connection_monitor
  }
}

output "resource_group_name" {
  description = "Resource group name when enable_network is true."
  value       = var.enable_network ? azurerm_resource_group.lab[0].name : null
}

output "source_vm_id" {
  description = "Source VM resource ID when enable_network is true."
  value       = var.enable_network ? azurerm_linux_virtual_machine.source[0].id : null
}

output "log_analytics_workspace_id" {
  description = "Log Analytics workspace resource ID when enable_network is true."
  value       = var.enable_network ? azurerm_log_analytics_workspace.lab[0].id : null
}

output "connection_monitor_id" {
  description = "Connection Monitor resource ID when both flags are true."
  value       = (var.enable_network && var.enable_connection_monitor) ? azurerm_network_connection_monitor.lab[0].id : null
}
