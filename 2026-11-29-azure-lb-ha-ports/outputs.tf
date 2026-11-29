output "load_balancer_enabled" {
  description = "Whether the internal Standard Load Balancer resources are enabled."
  value       = var.enable_load_balancer
}

output "ha_ports_enabled" {
  description = "Whether the HA Ports load-balancing rule is enabled."
  value       = var.enable_load_balancer && var.enable_ha_ports
}

output "load_balancer_id" {
  description = "Resource ID of the internal Standard Load Balancer (null when disabled)."
  value       = try(azurerm_lb.internal[0].id, null)
}

output "load_balancer_private_ip" {
  description = "Static private frontend IP address of the internal Standard Load Balancer (null when disabled)."
  value       = try(azurerm_lb.internal[0].frontend_ip_configuration[0].private_ip_address, null)
}

output "backend_pool_id" {
  description = "Resource ID of the NVA backend address pool (null when disabled)."
  value       = try(azurerm_lb_backend_address_pool.nva[0].id, null)
}

output "ha_ports_rule_id" {
  description = "Resource ID of the HA Ports rule (null when disabled)."
  value       = try(azurerm_lb_rule.ha_ports[0].id, null)
}
