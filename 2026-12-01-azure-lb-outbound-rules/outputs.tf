output "safety_status" {
  description = "Shows which opt-in flags are active. All default to false so zero billable resources are created unless you opt in."
  value = {
    enable_lab_foundation                  = var.enable_lab_foundation
    enable_load_balancer                   = var.enable_load_balancer
    enable_public_ip_prefix                = var.enable_public_ip_prefix
    enable_inbound_rule_with_disabled_snat = var.enable_inbound_rule_with_disabled_snat
    enable_outbound_rule                   = var.enable_outbound_rule
  }
}

output "resource_group_name" {
  description = "Created lab resource group name (null when disabled)."
  value       = local.create_foundation ? azurerm_resource_group.lab[0].name : null
}

output "load_balancer_id" {
  description = "Created Standard Load Balancer ID (null when disabled)."
  value       = local.create_lb ? azurerm_lb.lab[0].id : null
}

output "outbound_rule_summary" {
  description = "Configured outbound rule settings (null when disabled)."
  value = local.create_outbound_rule ? {
    name                     = azurerm_lb_outbound_rule.lab[0].name
    protocol                 = azurerm_lb_outbound_rule.lab[0].protocol
    allocated_outbound_ports = azurerm_lb_outbound_rule.lab[0].allocated_outbound_ports
    idle_timeout_in_minutes  = azurerm_lb_outbound_rule.lab[0].idle_timeout_in_minutes
    enable_tcp_reset         = azurerm_lb_outbound_rule.lab[0].enable_tcp_reset
  } : null
}
