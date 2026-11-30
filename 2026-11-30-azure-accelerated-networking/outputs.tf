output "safe_mode_summary" {
  description = "Shows which opt-in resource tiers are currently enabled."
  value = {
    network_foundation_enabled = local.create_foundation
    accelerated_nic_enabled    = local.create_nic
    test_vm_enabled            = local.create_vm
  }
}

output "nic_name" {
  description = "Name of the optional NIC (null when enable_accelerated_nic is false)."
  value       = local.create_nic ? azurerm_network_interface.accelerated[0].name : null
}

output "nic_accelerated_networking" {
  description = "Configured accelerated_networking_enabled state on the optional NIC."
  value       = local.create_nic ? azurerm_network_interface.accelerated[0].accelerated_networking_enabled : null
}

output "nic_private_ip" {
  description = "Private IP address assigned to the optional NIC."
  value       = local.create_nic ? azurerm_network_interface.accelerated[0].private_ip_address : null
}

output "vm_name" {
  description = "Name of the optional test VM (null when enable_test_vm is false)."
  value       = local.create_vm ? azurerm_linux_virtual_machine.lab[0].name : null
}
