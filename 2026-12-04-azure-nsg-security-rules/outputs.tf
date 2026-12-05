output "lab_safety_mode" {
  description = "Confirms whether any resources are opted in for creation."
  value       = !(var.enable_resource_group || var.enable_network || var.enable_nsg || var.enable_nsg_rules || var.enable_subnet_association) ? "SAFE_DRY_MODE_NO_RESOURCES" : "OPT_IN_ENABLED"
}

output "resource_group_name" {
  description = "Created resource group name, or null when enable_resource_group is false."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "nsg_id" {
  description = "Created NSG resource ID, or null when enable_nsg is false."
  value       = try(azurerm_network_security_group.app[0].id, null)
}

output "subnet_id" {
  description = "Created subnet resource ID, or null when enable_network is false."
  value       = try(azurerm_subnet.app[0].id, null)
}
