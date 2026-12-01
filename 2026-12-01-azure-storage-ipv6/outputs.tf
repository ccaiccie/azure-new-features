output "lab_mode" {
  description = "Indicates whether any billable Azure resources are enabled in this configuration."
  value       = local.create_rg ? "OPTED_IN" : "SAFE_DEFAULT_ZERO_RESOURCES"
}

output "resource_group_name" {
  description = "Created resource group name, or null when enable_resource_group is false."
  value       = local.create_rg ? azurerm_resource_group.lab[0].name : null
}

output "storage_account_name" {
  description = "Created StorageV2 account name, or null when enable_storage_account is false."
  value       = local.create_storage ? azurerm_storage_account.lab[0].name : null
}

output "ipv4_blob_endpoint" {
  description = "Default IPv4 Blob endpoint URL, or null when not created."
  value       = local.create_storage ? azurerm_storage_account.lab[0].primary_blob_endpoint : null
}

output "expected_ipv6_endpoints" {
  description = "Expected dedicated -ipv6 public endpoints once publishIpv6Endpoint=true is enabled via Azure CLI or Portal."
  value = local.create_storage ? {
    blob  = "https://${azurerm_storage_account.lab[0].name}-ipv6.blob.core.windows.net"
    file  = "https://${azurerm_storage_account.lab[0].name}-ipv6.file.core.windows.net"
    table = "https://${azurerm_storage_account.lab[0].name}-ipv6.table.core.windows.net"
    queue = "https://${azurerm_storage_account.lab[0].name}-ipv6.queue.core.windows.net"
  } : null
}

output "next_cli_command" {
  description = "Documented Azure CLI command to enable IPv6 public endpoints after subscription feature registration."
  value = local.create_storage ? (
    "az storage account update --resource-group ${azurerm_resource_group.lab[0].name} --name ${azurerm_storage_account.lab[0].name} --publish-ipv6-endpoint=true"
  ) : "Set enable_resource_group = true and enable_storage_account = true to opt in."
}
