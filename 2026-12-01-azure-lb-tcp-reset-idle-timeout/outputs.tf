output "safe_default_mode" {
  description = "Confirms whether the lab is in zero-resource safe default mode (all enable_* flags false)."
  value       = !(var.enable_lab_network || var.enable_standard_lb || var.enable_lb_rule_tcp_reset || var.enable_inbound_nat_rule_tcp_reset || var.enable_outbound_rule_tcp_reset)
}

output "planned_settings_summary" {
  description = "Summary of configured idle timeout and TCP reset parameters (safe to inspect even when nothing is deployed)."
  value = {
    lb_rule = {
      enabled                 = local.deploy_lb_rule
      idle_timeout_in_minutes = var.lb_rule_idle_timeout_minutes
      enable_tcp_reset        = var.lb_rule_enable_tcp_reset
    }
    inbound_nat_rule = {
      enabled                 = local.deploy_nat_rule
      idle_timeout_in_minutes = var.nat_rule_idle_timeout_minutes
      enable_tcp_reset        = var.nat_rule_enable_tcp_reset
    }
    outbound_rule = {
      enabled                 = local.deploy_outbound_rule
      idle_timeout_in_minutes = var.outbound_rule_idle_timeout_minutes
      enable_tcp_reset        = var.outbound_rule_enable_tcp_reset
    }
  }
}

output "load_balancer_name" {
  description = "Name of the Standard Load Balancer if deployed."
  value       = local.deploy_lb ? azurerm_lb.lab[0].name : null
}

output "inbound_public_ip" {
  description = "Static Standard Public IP for the inbound frontend if deployed."
  value       = local.deploy_network ? azurerm_public_ip.lb_frontend[0].ip_address : null
}
