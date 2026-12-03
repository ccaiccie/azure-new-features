output "resource_group_name" {
  description = "Created resource group name, or null when disabled."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "vnet_id" {
  description = "Created VNet ID, or null when disabled."
  value       = try(azurerm_virtual_network.lab[0].id, null)
}

output "infrastructure_subnet_id" {
  description = "Dedicated infrastructure subnet ID, or null when disabled."
  value       = try(azurerm_subnet.infrastructure[0].id, null)
}

output "container_app_environment_default_domain" {
  description = "Default domain of the Container Apps environment, or null when disabled."
  value       = try(azurerm_container_app_environment.lab[0].default_domain, null)
}

output "container_app_environment_static_ip" {
  description = "Static IP of the Container Apps environment, or null when disabled."
  value       = try(azurerm_container_app_environment.lab[0].static_ip_address, null)
}

output "firewall_private_ip" {
  description = "Private IP of the optional Azure Firewall, or null when disabled."
  value       = try(azurerm_firewall.lab[0].ip_configuration[0].private_ip_address, null)
}

output "app_gateway_public_ip" {
  description = "Public IP of the optional Application Gateway WAF, or null when disabled."
  value       = try(azurerm_public_ip.app_gateway[0].ip_address, null)
}
