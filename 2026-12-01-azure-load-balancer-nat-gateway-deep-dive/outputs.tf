output "billable_resources_enabled" {
  description = "Confirms whether any billable Load Balancer or NAT Gateway resources are enabled."
  value = {
    enable_load_balancer = var.enable_load_balancer
    enable_nat_gateway   = var.enable_nat_gateway
  }
}

output "vnet_id" {
  description = "ID of the lab Virtual Network."
  value       = azurerm_virtual_network.lab.id
}

output "internal_lb_private_ip" {
  description = "Static frontend private IP of the internal Standard Load Balancer (null when disabled)."
  value       = var.enable_load_balancer ? azurerm_lb.internal_nva[0].frontend_ip_configuration[0].private_ip_address : null
}

output "nat_gateway_id" {
  description = "Resource ID of the Azure NAT Gateway (null when disabled)."
  value       = var.enable_nat_gateway ? azurerm_nat_gateway.outbound[0].id : null
}

output "nat_gateway_ip_prefix" {
  description = "Allocated contiguous public IPv4 prefix assigned to NAT Gateway (null when disabled)."
  value       = var.enable_nat_gateway ? azurerm_public_ip_prefix.nat[0].ip_prefix : null
}
