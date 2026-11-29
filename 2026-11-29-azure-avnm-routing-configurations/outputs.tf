output "lab_flags_summary" {
  description = "Shows which stages of the safe-by-default lab are currently enabled."
  value = {
    enable_network               = var.enable_network
    enable_network_manager       = var.enable_network_manager
    enable_routing_configuration = var.enable_routing_configuration
    enable_deploy                = var.enable_deploy
  }
}

output "network_manager_id" {
  description = "Resource ID of the Azure Virtual Network Manager (null when disabled)."
  value       = try(azurerm_network_manager.lab[0].id, null)
}

output "network_group_id" {
  description = "Resource ID of the target Network Group (null when disabled)."
  value       = try(azurerm_network_manager_network_group.spokes[0].id, null)
}

output "routing_configuration_id" {
  description = "Resource ID of the Routing Configuration (null when disabled)."
  value       = try(azurerm_network_manager_routing_configuration.lab[0].id, null)
}

output "routing_deployment_id" {
  description = "Resource ID of the Routing Deployment (null until enable_deploy = true)."
  value       = try(azurerm_network_manager_deployment.routing[0].id, null)
}
