output "lab_mode" {
  description = "Indicates whether any billable Azure resources are enabled."
  value       = var.enable_resource_group ? "opt-in-enabled" : "safe-default-zero-resources"
}

output "resource_group_name" {
  description = "Created Resource Group name, or null when enable_resource_group is false."
  value       = length(azurerm_resource_group.lab) > 0 ? azurerm_resource_group.lab[0].name : null
}

output "parent_zone_name" {
  description = "Created parent Azure Public DNS zone name, or null when disabled."
  value       = length(azurerm_dns_zone.parent) > 0 ? azurerm_dns_zone.parent[0].name : null
}

output "parent_zone_name_servers" {
  description = "Authoritative Azure Public DNS name servers for the parent zone, or empty list when disabled."
  value       = length(azurerm_dns_zone.parent) > 0 ? azurerm_dns_zone.parent[0].name_servers : []
}

output "child_zone_name" {
  description = "Created child Azure Public DNS zone name, or null when disabled."
  value       = length(azurerm_dns_zone.child) > 0 ? azurerm_dns_zone.child[0].name : null
}

output "next_step_cli_hint" {
  description = "Dry-run CLI walkthrough command for DNSSEC signing, DS records, validation, and safe unsigning."
  value       = "EXECUTE=0 RESOURCE_GROUP=${var.resource_group_name} PARENT_ZONE=${var.parent_zone_name} CHILD_LABEL=${var.child_zone_label} bash cli-walkthrough.sh"
}
