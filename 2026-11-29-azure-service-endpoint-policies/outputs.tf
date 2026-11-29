output "resource_group_name" {
  description = "Lab resource group name."
  value       = azurerm_resource_group.lab.name
}

output "subnet_id" {
  description = "ID of the workload subnet with Microsoft.Storage service endpoint enabled."
  value       = azurerm_subnet.app.id
}

output "service_endpoint_policy_id" {
  description = "ID of the service endpoint storage policy when enabled, otherwise null."
  value       = local.attach_policy ? azurerm_subnet_service_endpoint_storage_policy.lab[0].id : null
}

output "allowed_storage_account_id" {
  description = "ID of the allowed storage account when enable_storage_account = true, otherwise null."
  value       = var.enable_storage_account ? azurerm_storage_account.allowed[0].id : null
}

output "denied_storage_account_id" {
  description = "ID of the denied storage account when enable_storage_account = true, otherwise null."
  value       = var.enable_storage_account ? azurerm_storage_account.denied[0].id : null
}
