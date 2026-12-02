output "safe_by_default_status" {
  description = "Confirms whether any billable Azure resources are enabled."
  value = {
    enable_lab_resources         = var.enable_lab_resources
    enable_bastion_host          = var.enable_bastion_host
    enable_bastion_nsg           = var.enable_bastion_nsg
    enable_native_client_support = var.enable_native_client_support
    enable_ip_based_connection   = var.enable_ip_based_connection
    billable_resources_planned   = var.enable_lab_resources || var.enable_bastion_host
  }
}

output "bastion_host_id" {
  description = "Resource ID of the Azure Bastion host (null when not deployed)."
  value       = try(azurerm_bastion_host.lab[0].id, null)
}

output "bastion_dns_name" {
  description = "DNS name of the Azure Bastion host (null when not deployed)."
  value       = try(azurerm_bastion_host.lab[0].dns_name, null)
}
