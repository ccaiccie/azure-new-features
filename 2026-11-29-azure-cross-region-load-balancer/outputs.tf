output "safe_mode_status" {
  description = "Confirms whether billable load balancer and public IP resources are enabled."
  value = {
    enable_regional_load_balancer = var.enable_regional_load_balancer
    enable_global_load_balancer   = var.enable_global_load_balancer
    billable_resources_created    = var.enable_regional_load_balancer || (var.enable_global_load_balancer && var.enable_regional_load_balancer)
  }
}

output "global_public_ip" {
  description = "Static anycast Global-tier Public IP address (null when disabled)."
  value       = try(azurerm_public_ip.global[0].ip_address, null)
}

output "regional_r1_public_ip" {
  description = "Region 1 Standard Load Balancer Public IP address (null when disabled)."
  value       = try(azurerm_public_ip.regional_r1[0].ip_address, null)
}

output "regional_r2_public_ip" {
  description = "Region 2 Standard Load Balancer Public IP address (null when disabled)."
  value       = try(azurerm_public_ip.regional_r2[0].ip_address, null)
}
