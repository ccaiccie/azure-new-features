output "network_manager_id" {
  description = "Resource ID of the Azure Virtual Network Manager (null when disabled)."
  value       = try(azurerm_network_manager.lab[0].id, null)
}

output "root_pool_id" {
  description = "Resource ID of the root IPAM pool (null when disabled)."
  value       = try(azurerm_network_manager_ipam_pool.root[0].id, null)
}

output "child_pool_id" {
  description = "Resource ID of the child IPAM pool (null when disabled)."
  value       = try(azurerm_network_manager_ipam_pool.child[0].id, null)
}

output "static_cidr_id" {
  description = "Resource ID of the static CIDR reservation (null when disabled)."
  value       = try(azurerm_network_manager_ipam_pool_static_cidr.reserved[0].id, null)
}

output "demo_vnet_id" {
  description = "Resource ID of the optional demo VNet (null when disabled)."
  value       = try(azurerm_virtual_network.demo[0].id, null)
}

output "demo_vnet_allocated_prefixes" {
  description = "Allocated CIDR block(s) assigned by IPAM to the optional demo VNet."
  value       = try(azurerm_virtual_network.demo[0].ip_address_pool[0].allocated_ip_address_prefixes, null)
}
