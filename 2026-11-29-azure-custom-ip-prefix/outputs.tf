output "safe_mode_status" {
  description = "Confirms whether live custom or public prefix creation is disabled."
  value = {
    create_resource_group   = var.create_resource_group
    enable_custom_ip_prefix = var.enable_custom_ip_prefix
    enable_public_ip_prefix = var.enable_public_ip_prefix
    note                    = (!var.enable_custom_ip_prefix && !var.enable_public_ip_prefix) ? "Safe-by-default mode active: zero custom or public prefix resources created." : "Live prefix creation enabled."
  }
}

output "custom_ip_prefix_id" {
  description = "Resource ID of the azurerm_custom_ip_prefix when enabled."
  value       = var.enable_custom_ip_prefix ? azurerm_custom_ip_prefix.unified[0].id : null
}

output "derived_public_ip_prefix_id" {
  description = "Resource ID of the derived azurerm_public_ip_prefix when enabled."
  value       = (var.enable_custom_ip_prefix && var.enable_public_ip_prefix) ? azurerm_public_ip_prefix.derived[0].id : null
}

output "derived_public_ip_prefix_cidr" {
  description = "Allocated CIDR of the derived Public IP Prefix when enabled."
  value       = (var.enable_custom_ip_prefix && var.enable_public_ip_prefix) ? azurerm_public_ip_prefix.derived[0].ip_prefix : null
}
