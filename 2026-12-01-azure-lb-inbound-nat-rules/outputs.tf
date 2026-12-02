output "safe_by_default_status" {
  description = "Indicates whether all billable resources are disabled (safe zero-resource default)."
  value       = !(var.enable_resource_group || var.enable_network_and_lb || var.enable_single_vm_nat_rule || var.enable_backend_pool_nat_rule || var.enable_sample_vm)
}

output "load_balancer_public_ip" {
  description = "Standard Load Balancer frontend public IP address (null when disabled)."
  value       = try(azurerm_public_ip.lb_frontend[0].ip_address, null)
}

output "single_vm_nat_rule_summary" {
  description = "Summary of the Inbound NAT rule V1 mapping (null when disabled)."
  value = try({
    name          = azurerm_lb_nat_rule.single_vm_v1[0].name
    frontend_port = azurerm_lb_nat_rule.single_vm_v1[0].frontend_port
    backend_port  = azurerm_lb_nat_rule.single_vm_v1[0].backend_port
    protocol      = azurerm_lb_nat_rule.single_vm_v1[0].protocol
  }, null)
}

output "backend_pool_nat_rule_summary" {
  description = "Summary of the Inbound NAT rule V2 port range mapping (null when disabled)."
  value = try({
    name                = azurerm_lb_nat_rule.backend_pool_v2[0].name
    frontend_port_start = azurerm_lb_nat_rule.backend_pool_v2[0].frontend_port_start
    frontend_port_end   = azurerm_lb_nat_rule.backend_pool_v2[0].frontend_port_end
    backend_port        = azurerm_lb_nat_rule.backend_pool_v2[0].backend_port
    protocol            = azurerm_lb_nat_rule.backend_pool_v2[0].protocol
  }, null)
}

output "ssh_test_command" {
  description = "Example SSH command through the V1 inbound NAT rule (only populated when LB, V1 rule, and VM are enabled)."
  value = (
    local.create_vm && local.create_v1_rule
    ? "ssh -i /path/to/private-key.pem ${var.admin_username}@${azurerm_public_ip.lb_frontend[0].ip_address} -p ${var.single_vm_frontend_port}"
    : "Disabled by default. Opt in using a sandbox subscription and your own /32 CIDR."
  )
}
