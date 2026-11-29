output "resource_group_name" {
  description = "Resource group created for the lab."
  value       = azurerm_resource_group.lab.name
}

output "virtual_network_id" {
  description = "Virtual network ID."
  value       = azurerm_virtual_network.lab.id
}

output "network_security_group_id" {
  description = "Network security group ID attached to both lab subnets."
  value       = azurerm_network_security_group.lab.id
}

output "application_security_group_ids" {
  description = "Map of created ASG IDs (empty when enable_application_security_groups is false)."
  value = var.enable_application_security_groups ? {
    web   = azurerm_application_security_group.web[0].id
    logic = azurerm_application_security_group.logic[0].id
    db    = azurerm_application_security_group.db[0].id
  } : {}
}
