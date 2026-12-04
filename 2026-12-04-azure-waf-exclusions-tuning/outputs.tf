output "safe_mode_summary" {
  description = "Shows which optional lab toggles are currently enabled."
  value = {
    enable_resource_group = var.enable_resource_group
    enable_waf_policy     = var.enable_waf_policy
    enable_exclusions     = var.enable_exclusions
    enable_rule_overrides = var.enable_rule_overrides
    enable_log_scrubbing  = var.enable_log_scrubbing
    enable_app_gateway    = var.enable_app_gateway
    waf_mode              = var.waf_mode
    managed_rule_set      = "${var.managed_rule_set_type} ${var.managed_rule_set_version}"
  }
}

output "waf_policy_id" {
  description = "Resource ID of the WAF policy when enable_waf_policy is true, otherwise null."
  value       = length(azurerm_web_application_firewall_policy.lab) > 0 ? azurerm_web_application_firewall_policy.lab[0].id : null
}

output "app_gateway_id" {
  description = "Resource ID of the WAF_v2 Application Gateway when enable_app_gateway is true, otherwise null."
  value       = length(azurerm_application_gateway.lab) > 0 ? azurerm_application_gateway.lab[0].id : null
}
