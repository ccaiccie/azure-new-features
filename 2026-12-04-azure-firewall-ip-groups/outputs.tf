output "lab_mode" {
  description = "Confirms whether any resources are enabled (safe-by-default is all false)."
  value = {
    enable_resource_group        = var.enable_resource_group
    enable_ip_groups             = var.enable_ip_groups
    enable_firewall_policy       = var.enable_firewall_policy
    enable_rule_collection_group = var.enable_rule_collection_group
  }
}

output "branch_offices_ip_group_id" {
  description = "Resource ID of the branch offices IP Group (null when disabled)."
  value       = try(azurerm_ip_group.branch_offices[0].id, null)
}

output "shared_services_ip_group_id" {
  description = "Resource ID of the shared services IP Group (null when disabled)."
  value       = try(azurerm_ip_group.shared_services[0].id, null)
}

output "partner_ingress_ip_group_id" {
  description = "Resource ID of the partner ingress IP Group (null when disabled)."
  value       = try(azurerm_ip_group.partner_ingress[0].id, null)
}

output "firewall_policy_id" {
  description = "Resource ID of the Azure Firewall Policy (null when disabled)."
  value       = try(azurerm_firewall_policy.lab[0].id, null)
}
