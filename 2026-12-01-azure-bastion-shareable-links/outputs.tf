output "safe_mode_status" {
  description = "Summary showing which optional lab components are enabled. All default to false."
  value = {
    enable_lab_network     = var.enable_lab_network
    enable_bastion_host    = var.enable_bastion_host
    enable_shareable_links = var.enable_shareable_links
    enable_demo_vm         = var.enable_demo_vm
  }
}

output "resource_group_name" {
  description = "Name of the optional lab resource group, or null when disabled."
  value       = local.create_network ? azurerm_resource_group.lab[0].name : null
}

output "bastion_host_name" {
  description = "Name of the optional lab Bastion host, or null when disabled."
  value       = local.create_bastion ? azurerm_bastion_host.lab[0].name : null
}

output "bastion_dns_name" {
  description = "FQDN of the optional lab Bastion host, or null when disabled."
  value       = local.create_bastion ? azurerm_bastion_host.lab[0].dns_name : null
}

output "demo_vm_private_ip" {
  description = "Private IP address of the optional lab test VM (no public IP is attached), or null when disabled."
  value       = local.create_demo_vm ? azurerm_network_interface.demo_vm[0].private_ip_address : null
}
