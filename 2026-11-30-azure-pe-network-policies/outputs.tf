output "configured_policy_mode" {
  description = "Requested private_endpoint_network_policies setting for the private endpoint subnet."
  value       = var.private_endpoint_network_policies
}

output "resource_group_name" {
  description = "Resource group name if enable_network_foundation is true, otherwise null."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "subnet_name" {
  description = "Private endpoint subnet name if enable_network_foundation is true, otherwise null."
  value       = try(azurerm_subnet.pe[0].name, null)
}

output "subnet_policy_applied" {
  description = "Applied private_endpoint_network_policies value on the subnet, or null when disabled."
  value       = try(azurerm_subnet.pe[0].private_endpoint_network_policies, null)
}

output "private_endpoint_ip" {
  description = "Private IP address assigned to the optional private endpoint, or null when not deployed."
  value       = try(azurerm_private_endpoint.blob[0].private_service_connection[0].private_ip_address, null)
}
