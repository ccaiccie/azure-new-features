output "deployment_mode" {
  description = "Shows whether billable resources are enabled."
  value = (
    var.enable_network && var.enable_dns_resolver
    ? "ACTIVE - Billable DNS Private Resolver endpoints and ruleset enabled"
    : (var.enable_network ? "NETWORK ONLY - Resolver disabled" : "SAFE DRY RUN - Zero resources created")
  )
}

output "inbound_endpoint_ip" {
  description = "Private IP address assigned to the inbound endpoint (null when resolver is disabled)."
  value       = try(azurerm_private_dns_resolver_inbound_endpoint.hub[0].ip_configurations[0].private_ip_address, null)
}

output "dns_resolver_id" {
  description = "Resource ID of the Azure DNS Private Resolver (null when disabled)."
  value       = try(azurerm_private_dns_resolver.hub[0].id, null)
}

output "forwarding_ruleset_id" {
  description = "Resource ID of the DNS forwarding ruleset (null when disabled)."
  value       = try(azurerm_private_dns_resolver_dns_forwarding_ruleset.onprem[0].id, null)
}

output "private_dns_zone_name" {
  description = "Name of the sample Azure Private DNS zone (null when disabled)."
  value       = try(azurerm_private_dns_zone.app[0].name, null)
}
