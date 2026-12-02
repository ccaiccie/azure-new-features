output "safety_status" {
  description = "Confirms whether any billable Azure resources are enabled in this configuration."
  value = (
    var.enable_resource_group ||
    var.enable_traffic_manager_profile ||
    var.enable_external_endpoints ||
    var.enable_nested_profile
  ) ? "OPTED_IN: Review terraform plan carefully before applying." : "SAFE_BY_DEFAULT: All enable_* flags are false; zero billable resources will be created."
}

output "planned_profile_fqdn" {
  description = "Expected Traffic Manager FQDN when enable_traffic_manager_profile is true."
  value       = "${var.dns_relative_name}.trafficmanager.net"
}

output "created_profile_fqdn" {
  description = "Actual Traffic Manager profile FQDN if created."
  value       = try(azurerm_traffic_manager_profile.primary[0].fqdn, null)
}

output "created_child_profile_fqdn" {
  description = "Actual nested child Traffic Manager profile FQDN if created."
  value       = try(azurerm_traffic_manager_profile.child[0].fqdn, null)
}
