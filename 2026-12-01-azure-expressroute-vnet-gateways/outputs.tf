output "deployment_mode" {
  description = "Shows whether any resources are enabled or if the lab is in zero-cost safe mode."
  value       = local.create_rg ? "OPTED_IN" : "SAFE_DEFAULT_NO_RESOURCES"
}

output "selected_gateway_sku" {
  description = "Configured ExpressRoute gateway SKU."
  value       = var.gateway_sku
}

output "selected_sku_is_az_enabled" {
  description = "True when the chosen SKU belongs to the Availability Zone-enabled family."
  value       = contains(local.az_enabled_skus, var.gateway_sku)
}

output "selected_sku_supports_fastpath" {
  description = "True when the chosen SKU supports ExpressRoute FastPath per official docs (ErGwScale requires minimum 10 scale units)."
  value       = contains(local.fastpath_capable_skus, var.gateway_sku)
}

output "gateway_subnet_name" {
  description = "Gateway subnet name (must always be GatewaySubnet)."
  value       = local.create_vnet ? azurerm_subnet.gateway[0].name : "GatewaySubnet (not deployed)"
}

output "expressroute_gateway_id" {
  description = "Resource ID of the ExpressRoute virtual network gateway if created."
  value       = local.create_gw ? azurerm_virtual_network_gateway.expressroute[0].id : null
}
