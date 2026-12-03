output "lab_enabled" {
  description = "Whether the lab created Azure resources (false by default for zero cost)."
  value       = var.enable_lab
}

output "primary_vnet_name" {
  description = "Primary encrypted virtual network name when enable_lab is true."
  value       = var.enable_lab ? azurerm_virtual_network.primary[0].name : null
}

output "primary_vnet_encryption_enforcement" {
  description = "Configured Virtual Network encryption enforcement mode when enable_lab is true."
  value       = var.enable_lab ? var.encryption_enforcement : null
}

output "peered_vnet_name" {
  description = "Optional peered encrypted virtual network name when enable_lab and enable_peered_vnet are true."
  value       = var.enable_lab && var.enable_peered_vnet ? azurerm_virtual_network.peer[0].name : null
}
