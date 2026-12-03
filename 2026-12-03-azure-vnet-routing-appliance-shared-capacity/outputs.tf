output "lab_mode" {
  description = "Summary of active opt-in flags. All flags default to false so apply creates zero billable resources."
  value = {
    enable_base_network         = var.enable_base_network
    enable_shared_capacity_pool = var.enable_shared_capacity_pool
    enable_extra_consumer       = var.enable_extra_consumer
    enable_sample_udrs          = var.enable_sample_udrs
  }
}

output "provider_vna_id" {
  description = "Full Azure resource ID of the 200-Gbps capacity provider appliance (null when disabled)."
  value       = try(azapi_resource.provider_vna[0].id, null)
}

output "consumer_vna_id" {
  description = "Full Azure resource ID of the first shared capacity consumer appliance (null when disabled)."
  value       = try(azapi_resource.consumer_vna[0].id, null)
}

output "extra_consumer_vna_id" {
  description = "Full Azure resource ID of the optional second consumer appliance (null when disabled)."
  value       = try(azapi_resource.extra_consumer_vna[0].id, null)
}
