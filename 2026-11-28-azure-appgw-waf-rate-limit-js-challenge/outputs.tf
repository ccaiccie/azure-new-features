output "resource_group_name" {
  description = "Name of the lab resource group."
  value       = azurerm_resource_group.lab.name
}

output "waf_policy_id" {
  description = "Resource ID of the Application Gateway WAF policy."
  value       = azurerm_web_application_firewall_policy.lab.id
}

output "waf_mode" {
  description = "Active WAF policy mode (Detection or Prevention)."
  value       = var.waf_mode
}

output "application_gateway_deployed" {
  description = "Whether the billable WAF_v2 Application Gateway was created."
  value       = var.deploy_application_gateway
}

output "application_gateway_public_ip" {
  description = "Public IP address of the Application Gateway (null if deploy_application_gateway is false)."
  value       = var.deploy_application_gateway ? azurerm_public_ip.appgw[0].ip_address : null
}

output "backend_default_hostname" {
  description = "Default hostname of the lab backend web app (null if deploy_application_gateway is false)."
  value       = var.deploy_application_gateway ? azurerm_linux_web_app.lab_backend[0].default_hostname : null
}
