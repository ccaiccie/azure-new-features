output "deployment_mode" {
  description = "Indicates whether opt-in lab resources are enabled or in safe zero-resource dry-run mode."
  value       = local.create_appgw ? "opt-in-deployed" : "safe-zero-resource-default"
}

output "resource_group_name" {
  description = "Lab resource group name when enable_resource_group = true."
  value       = local.create_rg ? azurerm_resource_group.lab[0].name : null
}

output "application_gateway_name" {
  description = "Lab Application Gateway name when enable_application_gateway = true."
  value       = local.create_appgw ? azurerm_application_gateway.lab[0].name : null
}

output "custom_probe_summary" {
  description = "Planned custom health probe configuration summary."
  value = {
    probe_name          = local.custom_probe_name
    protocol            = var.probe_protocol
    host                = var.probe_host
    port                = var.probe_port
    path                = var.probe_path
    interval_seconds    = var.probe_interval_seconds
    timeout_seconds     = var.probe_timeout_seconds
    unhealthy_threshold = var.probe_unhealthy_threshold
    minimum_servers     = var.probe_min_servers
    match_status_codes  = var.probe_match_status_codes
  }
}
