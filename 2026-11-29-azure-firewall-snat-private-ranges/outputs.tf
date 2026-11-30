output "planned_mode_summary" {
  description = "Shows which optional components are enabled. Defaults create zero resources."
  value = {
    resource_group_enabled  = local.create_rg
    firewall_policy_enabled = local.create_policy
    hub_network_enabled     = local.create_hub
    azure_firewall_enabled  = local.create_firewall
    route_server_enabled    = local.create_rs
  }
}

output "firewall_policy_snat_config" {
  description = "Active SNAT configuration on the Firewall Policy when created."
  value = local.create_policy ? {
    policy_name                       = azurerm_firewall_policy.lab[0].name
    private_ip_ranges                 = azurerm_firewall_policy.lab[0].private_ip_ranges
    auto_learn_private_ranges_enabled = azurerm_firewall_policy.lab[0].auto_learn_private_ranges_enabled
  } : null
}

output "azure_firewall_private_ip" {
  description = "Azure Firewall private IP in AzureFirewallSubnet when created."
  value       = local.create_firewall ? azurerm_firewall.lab[0].ip_configuration[0].private_ip_address : null
}

output "route_server_virtual_router_ips" {
  description = "Azure Route Server virtual router IPs when created."
  value       = local.create_rs ? azurerm_route_server.lab[0].virtual_router_ips : null
}
