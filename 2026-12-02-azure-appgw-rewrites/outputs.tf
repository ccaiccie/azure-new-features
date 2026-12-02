output "lab_deployment_mode" {
  description = "Confirms whether billable resources are enabled or skipped (safe-by-default)."
  value = local.create_gateway ? "app_gateway_enabled" : (
    local.create_network ? "network_only_enabled" : "safe_dry_run_zero_resources"
  )
}

output "resource_group_name" {
  description = "Lab resource group name (null when enable_lab_network is false)."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "application_gateway_name" {
  description = "Lab Application Gateway name (null when enable_app_gateway is false)."
  value       = try(azurerm_application_gateway.lab[0].name, null)
}

output "rewrite_rule_set_name" {
  description = "Configured rewrite rule set name when Application Gateway is enabled."
  value       = local.create_gateway ? local.rewrite_rule_set_name : null
}

output "public_ip_address" {
  description = "Lab frontend public IP address (null when enable_lab_network is false)."
  value       = try(azurerm_public_ip.appgw[0].ip_address, null)
}
