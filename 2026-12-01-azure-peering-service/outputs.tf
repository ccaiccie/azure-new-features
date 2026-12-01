output "deployment_mode" {
  description = "Indicates whether this plan/apply is in safe zero-resource mode or opt-in deployment mode."
  value       = local.create_rg ? "opt-in-active" : "safe-default-zero-resources"
}

output "resource_group_id" {
  description = "Resource group ID if enable_resource_group is true; otherwise null."
  value       = try(azurerm_resource_group.lab[0].id, null)
}

output "peering_service_id" {
  description = "Azure Peering Service resource ID if opted in; otherwise null."
  value       = try(azapi_resource.peering_service[0].id, null)
}

output "peering_service_prefix_id" {
  description = "Azure Peering Service prefix resource ID if opted in; otherwise null."
  value       = try(azapi_resource.peering_service_prefix[0].id, null)
}

output "planned_arm_resource_types" {
  description = "Official ARM resource types modeled by this lab."
  value = [
    "Microsoft.Peering/peeringServices@2025-05-01",
    "Microsoft.Peering/peeringServices/prefixes@2025-05-01"
  ]
}
