output "resolver_created" {
  description = "Indicates whether the opt-in Private DNS Resolver resources were created."
  value       = var.create_resolver
}

output "resolver_name" {
  description = "Name of the Azure DNS Private Resolver (null when create_resolver is false)."
  value       = var.create_resolver ? azurerm_private_dns_resolver.lab[0].name : null
}

output "inbound_endpoint_name" {
  description = "Name of the inbound endpoint."
  value       = var.create_resolver ? azurerm_private_dns_resolver_inbound_endpoint.lab[0].name : null
}

output "outbound_endpoint_name" {
  description = "Name of the outbound endpoint."
  value       = var.create_resolver ? azurerm_private_dns_resolver_outbound_endpoint.lab[0].name : null
}

output "forwarding_ruleset_name" {
  description = "Name of the DNS forwarding ruleset."
  value       = var.create_resolver ? azurerm_private_dns_resolver_dns_forwarding_ruleset.lab[0].name : null
}

output "billing_reminder" {
  description = "Reminder to destroy lab resources promptly."
  value       = var.create_resolver ? "BILLING ACTIVE: Run 'terraform destroy -var=\"create_resolver=true\"' as soon as you finish testing." : "No resources created (create_resolver = false). Set create_resolver = true in terraform.tfvars only when ready to incur hourly Azure charges."
}
