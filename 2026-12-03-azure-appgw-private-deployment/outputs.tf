output "safety_status" {
  description = "Shows which optional lab components are enabled."
  value = {
    enable_resource_group      = var.enable_resource_group
    enable_vnet                = var.enable_vnet
    enable_nsg                 = var.enable_nsg
    enable_route_table         = var.enable_route_table
    enable_application_gateway = var.enable_application_gateway
    enable_private_frontend    = var.enable_private_frontend
    billable_appgw_created     = local.create_appgw
  }
}

output "resource_group_name" {
  description = "Created Resource Group name, or null when disabled."
  value       = local.create_rg ? azurerm_resource_group.this[0].name : null
}

output "appgw_subnet_id" {
  description = "Delegated Application Gateway subnet ID, or null when disabled."
  value       = local.create_vnet ? azurerm_subnet.appgw[0].id : null
}

output "application_gateway_id" {
  description = "Created private-only Application Gateway ID, or null when disabled."
  value       = local.create_appgw ? azurerm_application_gateway.this[0].id : null
}

output "private_frontend_ip" {
  description = "Configured private frontend IP address when enabled."
  value       = local.create_appgw ? var.appgw_private_frontend_ip : null
}
