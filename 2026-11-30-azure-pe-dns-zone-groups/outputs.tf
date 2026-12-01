output "lab_safety_mode" {
  description = "Confirms whether any billable Azure resources are enabled."
  value = (
    var.enable_network_base ||
    var.enable_storage_target ||
    var.enable_private_dns_zone ||
    var.enable_private_endpoint ||
    var.enable_dns_zone_group
  ) ? "OPTED_IN_BILLABLE_RESOURCES_ENABLED" : "SAFE_DEFAULT_ZERO_RESOURCES"
}

output "private_dns_zone_name" {
  description = "Private DNS zone name configured when enable_private_dns_zone is true."
  value       = try(azurerm_private_dns_zone.blob[0].name, null)
}

output "private_endpoint_private_ip" {
  description = "Private IP address assigned to the Private Endpoint NIC when enabled."
  value       = try(azurerm_private_endpoint.blob[0].private_service_connection[0].private_ip_address, null)
}

output "dns_zone_group_attached" {
  description = "Whether the private_dns_zone_group block is attached to the Private Endpoint."
  value       = local.attach_zg
}
