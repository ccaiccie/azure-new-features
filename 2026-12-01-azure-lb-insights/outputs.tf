output "safe_mode_status" {
  description = "Confirms whether any billable lab resources are enabled."
  value       = local.create_network ? "OPTED IN: review terraform plan before applying and run terraform destroy when done." : "SAFE BY DEFAULT: all enable_* flags are false (0 billable resources)."
}

output "resource_group_name" {
  description = "Name of the optional lab resource group, or null when disabled."
  value       = local.create_network ? azurerm_resource_group.lab[0].name : null
}

output "load_balancer_id" {
  description = "Resource ID of the optional Standard Load Balancer, or null when disabled."
  value       = local.create_lb ? azurerm_lb.lab[0].id : null
}

output "load_balancer_frontend_ip" {
  description = "Frontend public IP address of the optional Standard Load Balancer, or null when disabled."
  value       = local.create_lb ? azurerm_public_ip.lb_frontend[0].ip_address : null
}

output "log_analytics_workspace_id" {
  description = "Resource ID of the optional Log Analytics workspace, or null when disabled."
  value       = local.create_diagnostics ? azurerm_log_analytics_workspace.lab[0].id : null
}
