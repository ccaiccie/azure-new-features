output "enabled_flags" {
  description = "Summary of opt-in flags (all default to false for zero-cost safety)."
  value = {
    enable_network     = var.enable_network
    enable_app_service = var.enable_app_service
    enable_nat_gateway = var.enable_nat_gateway
  }
}

output "integration_subnet_id" {
  description = "Resource ID of the delegated App Service integration subnet, if enabled."
  value       = var.enable_network ? azurerm_subnet.integration[0].id : null
}

output "web_app_default_hostname" {
  description = "Default hostname of the Linux Web App, if enabled."
  value       = (var.enable_network && var.enable_app_service) ? azurerm_linux_web_app.lab[0].default_hostname : null
}

output "nat_gateway_public_ip" {
  description = "Static outbound public IP address of the optional NAT Gateway, if enabled."
  value       = (var.enable_network && var.enable_nat_gateway) ? azurerm_public_ip.nat[0].ip_address : null
}
