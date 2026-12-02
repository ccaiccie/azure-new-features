output "safe_default_mode" {
  description = "Confirms whether all billable Private Link and DNS resources are disabled."
  value       = !(local.create_foundation || local.create_storage || local.create_pe || local.create_dns)
}

output "storage_account_blob_fqdn" {
  description = "Blob FQDN of the optional lab Storage Account (null when disabled)."
  value       = local.create_storage ? replace(replace(azurerm_storage_account.lab[0].primary_blob_endpoint, "https://", ""), "/", "") : null
}

output "private_endpoint_private_ip" {
  description = "Dynamic private IP assigned to the Private Endpoint NIC (null when disabled)."
  value       = local.create_pe ? azurerm_private_endpoint.storage_blob[0].private_service_connection[0].private_ip_address : null
}

output "private_dns_zone_name" {
  description = "Private DNS zone name when enabled (null when disabled)."
  value       = local.create_dns ? azurerm_private_dns_zone.blob[0].name : null
}
