output "lab_safety_summary" {
  description = "Confirms whether billable Front Door resources are enabled."
  value = {
    enable_front_door_profile  = var.enable_front_door_profile
    enable_front_door_endpoint = var.enable_front_door_endpoint
    enable_waf_policy          = var.enable_waf_policy
    sku_selected               = var.front_door_sku_name
    reminder                   = "Run 'terraform destroy' the same day if you enabled any Front Door profile."
  }
}

output "front_door_profile_id" {
  description = "Resource ID of the Azure Front Door profile (null when disabled)."
  value       = try(azurerm_cdn_frontdoor_profile.lab[0].id, null)
}

output "front_door_endpoint_hostname" {
  description = "Default azurefd.net hostname of the endpoint (null when disabled)."
  value       = try(azurerm_cdn_frontdoor_endpoint.lab[0].host_name, null)
}
