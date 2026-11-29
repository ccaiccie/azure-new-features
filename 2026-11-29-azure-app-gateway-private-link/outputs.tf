output "resource_group_name" {
  description = "Resource group created for the lab."
  value       = azurerm_resource_group.this.name
}

output "provider_privatelink_subnet_id" {
  description = "Dedicated Private Link subnet ID (Private Link Service Network Policies disabled)."
  value       = azurerm_subnet.privatelink.id
}

output "consumer_pe_subnet_id" {
  description = "Consumer VNet subnet ID reserved for Private Endpoints."
  value       = azurerm_subnet.consumer_pe.id
}

output "application_gateway_id" {
  description = "Application Gateway Resource ID (used when creating Private Endpoints, including cross-tenant)."
  value       = var.enable_application_gateway ? azurerm_application_gateway.this[0].id : "disabled (enable_application_gateway = false)"
}

output "target_subresource_name" {
  description = "Frontend IP configuration name to pass as --group-id / subresource_names."
  value       = local.frontend_ip_name
}

output "private_endpoint_ip" {
  description = "Private IP address assigned to the consumer Private Endpoint NIC."
  value       = var.enable_application_gateway && var.enable_private_endpoint ? azurerm_private_endpoint.appgw[0].private_service_connection[0].private_ip_address : "disabled (enable_private_endpoint = false)"
}
