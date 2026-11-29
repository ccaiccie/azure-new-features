output "resource_group_name" {
  description = "Created Resource Group name."
  value       = azurerm_resource_group.lab.name
}

output "virtual_network_name" {
  description = "Created Virtual Network name."
  value       = azurerm_virtual_network.lab.name
}

output "private_subnet_name" {
  description = "Created Private Subnet name."
  value       = azurerm_subnet.private.name
}

output "private_subnet_default_outbound_access_enabled" {
  description = "Confirms whether default outbound access is enabled (false = Private Subnet)."
  value       = azurerm_subnet.private.default_outbound_access_enabled
}

output "nat_gateway_enabled" {
  description = "Whether the opt-in billable NAT Gateway resources were enabled."
  value       = var.enable_nat_gateway
}

output "nat_gateway_public_ip" {
  description = "Assigned static public IP address of the opt-in NAT Gateway, or null when disabled."
  value       = var.enable_nat_gateway ? azurerm_public_ip.nat[0].ip_address : null
}
