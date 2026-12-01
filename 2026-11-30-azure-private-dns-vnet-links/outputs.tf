output "lab_mode" {
  description = "Shows whether the configuration is in safe zero-resource mode or opt-in deployment mode."
  value       = local.create_rg ? "OPT_IN_RESOURCES_ENABLED" : "SAFE_DEFAULT_ZERO_RESOURCES"
}

output "private_dns_zone_name" {
  description = "Name of the Private DNS zone when enabled."
  value       = local.create_zone ? azurerm_private_dns_zone.lab[0].name : null
}

output "registration_link_name" {
  description = "Name of the auto-registration VNet link when enabled."
  value       = local.create_reg_link ? azurerm_private_dns_zone_virtual_network_link.registration[0].name : null
}

output "resolution_link_name" {
  description = "Name of the resolution-only VNet link when enabled."
  value       = local.create_res_link ? azurerm_private_dns_zone_virtual_network_link.resolution[0].name : null
}

output "sample_fqdn" {
  description = "Sample private FQDN when the static A record is enabled."
  value       = local.create_a_record ? azurerm_private_dns_a_record.sample[0].fqdn : null
}
