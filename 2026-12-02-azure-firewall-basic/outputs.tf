output "safe_mode_status" {
  description = "Shows which optional lab components are enabled (all false by default)."
  value = {
    enable_network_foundation = var.enable_network_foundation
    enable_firewall_policy    = var.enable_firewall_policy
    enable_firewall_basic     = var.enable_firewall_basic
    enable_workload_udr       = var.enable_workload_udr
  }
}

output "firewall_private_ip" {
  description = "Private IP of Azure Firewall Basic when deployed."
  value       = try(azurerm_firewall.basic[0].ip_configuration[0].private_ip_address, "not-deployed (enable_firewall_basic=false)")
}

output "firewall_data_public_ip" {
  description = "Data-plane Public IP of Azure Firewall Basic when deployed."
  value       = try(azurerm_public_ip.firewall_data[0].ip_address, "not-deployed (enable_firewall_basic=false)")
}

output "firewall_management_public_ip" {
  description = "Management-plane Public IP of Azure Firewall Basic when deployed."
  value       = try(azurerm_public_ip.firewall_mgmt[0].ip_address, "not-deployed (enable_firewall_basic=false)")
}

output "firewall_policy_id" {
  description = "Resource ID of the Basic Firewall Policy when deployed."
  value       = try(azurerm_firewall_policy.basic[0].id, "not-deployed (enable_firewall_policy=false)")
}
