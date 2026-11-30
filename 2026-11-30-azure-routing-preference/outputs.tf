output "resource_group_name" {
  description = "Created resource group name, or null when enable_resource_group is false."
  value       = var.enable_resource_group ? azurerm_resource_group.lab[0].name : null
}

output "public_ip_internet" {
  description = "Details of the Internet-routed Standard Public IP (null when disabled)."
  value = var.enable_public_ip_internet ? {
    name       = azurerm_public_ip.internet[0].name
    ip_address = azurerm_public_ip.internet[0].ip_address
    sku        = azurerm_public_ip.internet[0].sku
    zones      = azurerm_public_ip.internet[0].zones
    ip_tags    = azurerm_public_ip.internet[0].ip_tags
  } : null
}

output "public_ip_microsoft" {
  description = "Details of the default Microsoft-network Standard Public IP (null when disabled)."
  value = var.enable_public_ip_microsoft ? {
    name       = azurerm_public_ip.microsoft[0].name
    ip_address = azurerm_public_ip.microsoft[0].ip_address
    sku        = azurerm_public_ip.microsoft[0].sku
    zones      = azurerm_public_ip.microsoft[0].zones
    ip_tags    = azurerm_public_ip.microsoft[0].ip_tags
  } : null
}

output "public_ip_prefix" {
  description = "Details of the optional Standard IPv4 Public IP Prefix (null when disabled)."
  value = var.enable_public_ip_prefix ? {
    name      = azurerm_public_ip_prefix.lab_prefix[0].name
    ip_prefix = azurerm_public_ip_prefix.lab_prefix[0].ip_prefix
    sku       = azurerm_public_ip_prefix.lab_prefix[0].sku
    zones     = azurerm_public_ip_prefix.lab_prefix[0].zones
  } : null
}
