output "lab_safety_summary" {
  description = "Shows which optional lab components are enabled."
  value = {
    enable_resource_group    = var.enable_resource_group
    enable_vnets             = var.enable_vnets
    enable_ipv6_only_peering = var.enable_ipv6_only_peering
    enable_test_vms          = var.enable_test_vms
  }
}

output "resource_group_name" {
  description = "Name of the created Resource Group, or null when disabled."
  value       = try(azurerm_resource_group.lab[0].name, null)
}

output "vnet1_address_space" {
  description = "Address space of VNet 1 (overlapping IPv4 + unique IPv6), or null when disabled."
  value       = try(azurerm_virtual_network.vnet1[0].address_space, null)
}

output "vnet2_address_space" {
  description = "Address space of VNet 2 (overlapping IPv4 + unique IPv6), or null when disabled."
  value       = try(azurerm_virtual_network.vnet2[0].address_space, null)
}

output "peering_vnet1_to_vnet2_ipv6_only" {
  description = "Whether VNet 1 to VNet 2 peering is configured as IPv6-only."
  value       = try(azurerm_virtual_network_peering.vnet1_to_vnet2[0].only_ipv6_peering_enabled, null)
}

output "peering_vnet2_to_vnet1_ipv6_only" {
  description = "Whether VNet 2 to VNet 1 peering is configured as IPv6-only."
  value       = try(azurerm_virtual_network_peering.vnet2_to_vnet1[0].only_ipv6_peering_enabled, null)
}
