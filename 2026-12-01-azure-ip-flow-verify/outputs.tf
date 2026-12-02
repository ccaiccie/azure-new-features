output "lab_enabled_summary" {
  description = "Shows which optional lab components are enabled (all false by default)."
  value = {
    enable_lab_network      = var.enable_lab_network
    enable_custom_deny_rule = var.enable_custom_deny_rule
    enable_lab_vm           = var.enable_lab_vm
    enable_network_watcher  = var.enable_network_watcher
  }
}

output "resource_group_name" {
  description = "Name of the lab resource group, or null when enable_lab_network = false."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "vm_name" {
  description = "Name of the lab VM, or null when enable_lab_vm = false."
  value       = try(azurerm_linux_virtual_machine.lab[0].name, null)
}

output "nic_name" {
  description = "Name of the lab NIC, or null when enable_lab_vm = false."
  value       = try(azurerm_network_interface.lab[0].name, null)
}

output "vm_private_ip" {
  description = "Private IPv4 address assigned to the lab NIC, or null when enable_lab_vm = false."
  value       = try(azurerm_network_interface.lab[0].private_ip_address, null)
}
