output "resource_group_name" {
  description = "Lab resource group name."
  value       = azurerm_resource_group.lab.name
}

output "vnet_id" {
  description = "Lab virtual network resource ID."
  value       = azurerm_virtual_network.lab.id
}

output "bastion_enabled" {
  description = "Whether an Azure Bastion host was provisioned."
  value       = var.enable_bastion
}

output "bastion_sku" {
  description = "Configured Azure Bastion SKU (when enabled)."
  value       = var.enable_bastion ? var.bastion_sku : "none"
}

output "bastion_name" {
  description = "Name of the provisioned Azure Bastion host."
  value = (
    length(azurerm_bastion_host.developer) > 0 ? azurerm_bastion_host.developer[0].name :
    length(azurerm_bastion_host.dedicated) > 0 ? azurerm_bastion_host.dedicated[0].name :
    null
  )
}

output "bastion_dns_name" {
  description = "FQDN of the provisioned Azure Bastion host."
  value = (
    length(azurerm_bastion_host.developer) > 0 ? azurerm_bastion_host.developer[0].dns_name :
    length(azurerm_bastion_host.dedicated) > 0 ? azurerm_bastion_host.dedicated[0].dns_name :
    null
  )
}

output "bastion_private_only_enabled" {
  description = "Whether Private-Only deployment is enabled on the dedicated Bastion host."
  value       = length(azurerm_bastion_host.dedicated) > 0 ? azurerm_bastion_host.dedicated[0].private_only_enabled : false
}
