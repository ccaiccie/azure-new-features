output "safety_status" {
  description = "Confirms whether any billable resources are enabled in the current configuration."
  value = (var.enable_network || var.enable_metro_circuit || var.enable_metro_direct_port) ? (
    "WARNING: One or more billable ExpressRoute resources are enabled. Destroy when finished."
    ) : (
    "SAFE MODE: enable_network, enable_metro_circuit, and enable_metro_direct_port are all false. Zero billable resources will be created."
  )
}

output "selected_metro_peering_location" {
  description = "Configured Metro peering location name."
  value       = var.metro_peering_location
}

output "selected_service_provider" {
  description = "Configured ExpressRoute Metro service provider."
  value       = var.service_provider_name
}

output "metro_circuit_id" {
  description = "Resource ID of the ExpressRoute Metro circuit, if enabled."
  value       = var.enable_metro_circuit ? azurerm_express_route_circuit.metro[0].id : null
}

output "metro_direct_port_id" {
  description = "Resource ID of the ExpressRoute Direct Metro port, if enabled."
  value       = var.enable_metro_direct_port ? azurerm_express_route_port.metro_direct[0].id : null
}
