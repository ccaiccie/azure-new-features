output "resource_group_name" {
  description = "Resource group name."
  value       = azurerm_resource_group.lab.name
}

output "vnet_id" {
  description = "Virtual Network resource ID."
  value       = azurerm_virtual_network.lab.id
}

output "collector_nic_id" {
  description = "Collector NIC ID (null when enable_collector is false)."
  value       = var.enable_collector ? azurerm_network_interface.collector[0].id : null
}

output "source_nic_id" {
  description = "Source VM NIC ID (null when enable_source_vm is false)."
  value       = var.enable_source_vm ? azurerm_network_interface.source[0].id : null
}

output "vnet_tap_id" {
  description = "Virtual Network TAP resource ID (null when enable_vnet_tap or enable_collector is false)."
  value       = (var.enable_vnet_tap && var.enable_collector) ? azapi_resource.vnet_tap[0].id : null
}
