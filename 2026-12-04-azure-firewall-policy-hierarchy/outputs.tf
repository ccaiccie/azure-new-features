output "resource_group_name" {
  description = "Created resource group name, or null when enable_resource_group is false."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "parent_policy_id" {
  description = "Resource ID of the parent (base) Azure Firewall Policy, or null when disabled."
  value       = try(azurerm_firewall_policy.parent[0].id, null)
}

output "child_policy_id" {
  description = "Resource ID of the child Azure Firewall Policy, or null when disabled."
  value       = try(azurerm_firewall_policy.child[0].id, null)
}

output "child_base_policy_id" {
  description = "Parent policy ID linked on the child policy via base_policy_id, or null when disabled."
  value       = try(azurerm_firewall_policy.child[0].base_policy_id, null)
}

output "parent_rule_collection_group_id" {
  description = "Resource ID of the parent rule collection group, or null when disabled."
  value       = try(azurerm_firewall_policy_rule_collection_group.parent[0].id, null)
}

output "child_rule_collection_group_id" {
  description = "Resource ID of the child rule collection group, or null when disabled."
  value       = try(azurerm_firewall_policy_rule_collection_group.child[0].id, null)
}

output "firewall_id" {
  description = "Resource ID of the optional billable Azure Firewall instance, or null when enable_firewall_instance is false."
  value       = try(azurerm_firewall.sales[0].id, null)
}
