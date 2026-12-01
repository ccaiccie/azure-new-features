output "lab_deployed" {
  description = "Indicates whether any sandbox Azure resources were enabled."
  value       = var.enable_dns_zone
}

output "dns_zone_name_servers" {
  description = "Authoritative Azure DNS name servers assigned to the sandbox zone."
  value       = var.enable_dns_zone ? tolist(azurerm_dns_zone.lab[0].name_servers) : []
}

output "public_ip_address" {
  description = "Assigned IPv4 address of the sandbox Standard SKU Public IP."
  value       = var.enable_dns_zone && var.enable_public_ip_alias ? azurerm_public_ip.lab[0].ip_address : null
}

output "public_ip_alias_fqdn" {
  description = "FQDN of the Public IP alias A record (web01)."
  value       = var.enable_dns_zone && var.enable_public_ip_alias ? azurerm_dns_a_record.pip_alias[0].fqdn : null
}

output "same_zone_alias_fqdn" {
  description = "FQDN of the same-zone alias A record (test -> server)."
  value       = var.enable_dns_zone && var.enable_same_zone_alias ? azurerm_dns_a_record.same_zone_alias[0].fqdn : null
}

output "apex_alias_fqdn" {
  description = "FQDN of the zone apex (@) alias A record."
  value       = var.enable_dns_zone && var.enable_public_ip_alias && var.enable_apex_alias ? azurerm_dns_a_record.apex_alias[0].fqdn : null
}

output "verification_hint" {
  description = "Direct authoritative name server query command when the sandbox zone is enabled."
  value = var.enable_dns_zone ? (
    "nslookup web01.${var.dns_zone_name} ${tolist(azurerm_dns_zone.lab[0].name_servers)[0]}"
  ) : "Lab disabled (all enable_* flags are false). No resources deployed."
}
