output "billable_resources_enabled" {
  description = "Shows whether any billable Azure Firewall or Public IP flags are enabled."
  value = {
    enable_resource_group       = var.enable_resource_group
    enable_network              = var.enable_network
    enable_public_ip            = var.enable_public_ip
    enable_firewall_policy      = var.enable_firewall_policy
    enable_firewall             = var.enable_firewall
    enable_dnat_rule_collection = var.enable_dnat_rule_collection
    enable_backend_route        = var.enable_backend_route
  }
}

output "planned_dnat_translation" {
  description = "Summary of the configured DNAT rule mapping (safe dry-run view)."
  value = {
    source_addresses    = var.dnat_source_addresses
    destination_address = local.dnat_destination_ip
    destination_port    = var.dnat_destination_port
    translated_address  = var.dnat_translated_address
    translated_port     = var.dnat_translated_port
    protocols           = var.dnat_protocols
  }
}

output "firewall_policy_id" {
  description = "Firewall Policy ID if created."
  value       = try(azurerm_firewall_policy.this[0].id, null)
}

output "dnat_rule_collection_group_id" {
  description = "DNAT Rule Collection Group ID if created."
  value       = try(azurerm_firewall_policy_rule_collection_group.dnat[0].id, null)
}
