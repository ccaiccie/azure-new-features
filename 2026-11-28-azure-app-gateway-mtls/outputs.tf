output "billable_resources_enabled" {
  description = "Indicates whether billable Application Gateway resources are enabled."
  value       = var.enable_application_gateway
}

output "application_gateway_public_ip" {
  description = "Public IP address of the Application Gateway when enabled."
  value       = var.enable_application_gateway ? azurerm_public_ip.appgw[0].ip_address : "Disabled (enable_application_gateway = false)"
}

output "ssl_profile_mode" {
  description = "Configured mutual TLS mode on the SSL profile."
  value       = var.client_authentication_mode
}
