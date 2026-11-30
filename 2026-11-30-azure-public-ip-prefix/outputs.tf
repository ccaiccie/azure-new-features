output "safety_status" {
  description = "Shows which optional resources are currently enabled."
  value = {
    enable_resource_group    = var.enable_resource_group
    enable_public_ip_prefix  = var.enable_public_ip_prefix
    enable_derived_public_ip = var.enable_derived_public_ip
  }
}

output "resource_group_name" {
  description = "Name of the created Resource Group, or null when disabled."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "public_ip_prefix_cidr" {
  description = "Assigned contiguous CIDR block of the Public IP Prefix, or null when disabled."
  value       = try(azurerm_public_ip_prefix.lab[0].ip_prefix, null)
}

output "derived_public_ip_address" {
  description = "Static Public IP address allocated from the prefix, or null when disabled."
  value       = try(azurerm_public_ip.derived[0].ip_address, null)
}
