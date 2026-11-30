output "safe_mode_status" {
  description = "Confirms whether billable Virtual WAN hub resources are enabled."
  value = {
    enable_virtual_wan        = var.enable_virtual_wan
    enable_hub                = var.enable_hub
    enable_spoke_connection   = var.enable_spoke_connection
    enable_custom_route_table = var.enable_custom_route_table
    enable_routing_intent     = var.enable_routing_intent
    billable_hub_enabled      = local.create_hub
  }
}

output "virtual_wan_id" {
  description = "Resource ID of the Virtual WAN (null when enable_virtual_wan = false)."
  value       = try(azurerm_virtual_wan.this[0].id, null)
}

output "virtual_hub_id" {
  description = "Resource ID of the Virtual Hub (null when enable_hub = false)."
  value       = try(azurerm_virtual_hub.this[0].id, null)
}

output "virtual_hub_default_route_table_id" {
  description = "Default route table ID created automatically inside the Virtual Hub."
  value       = try(azurerm_virtual_hub.this[0].default_route_table_id, null)
}

output "custom_route_table_id" {
  description = "Custom route table ID (null unless enable_custom_route_table = true and enable_routing_intent = false)."
  value       = try(azurerm_virtual_hub_route_table.isolated[0].id, null)
}

output "hub_vnet_connection_id" {
  description = "Hub virtual network connection ID for the sample spoke VNet."
  value       = try(azurerm_virtual_hub_connection.spoke[0].id, null)
}

output "routing_intent_id" {
  description = "Virtual Hub Routing Intent resource ID (null unless enable_routing_intent = true)."
  value       = try(azurerm_virtual_hub_routing_intent.this[0].id, null)
}
