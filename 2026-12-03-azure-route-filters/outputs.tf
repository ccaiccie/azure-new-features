output "safe_mode_status" {
  description = "Confirms whether deployment toggles are disabled (zero resources created)."
  value = (
    var.enable_resource_group && var.enable_route_filter
    ? "OPTED-IN: Resource group and Route Filter enabled (no ExpressRoute circuit is created by this lab)."
    : "SAFE-BY-DEFAULT: enable_resource_group or enable_route_filter is false; zero billable resources are created."
  )
}

output "route_filter_id" {
  description = "Resource ID of the route filter if enabled, otherwise null."
  value       = try(azurerm_route_filter.this[0].id, null)
}

output "planned_bgp_communities" {
  description = "BGP community values configured for the Allow rule. Verify current values via official docs or Azure CLI."
  value       = var.bgp_communities
}

output "documented_attach_command" {
  description = "Official Azure CLI command pattern to attach this route filter to an existing provisioned ExpressRoute circuit's Microsoft peering."
  value       = "az network express-route peering update --circuit-name ${var.existing_circuit_name} -g ${var.resource_group_name} --name MicrosoftPeering --route-filter ${var.route_filter_name}"
}

output "documented_detach_command" {
  description = "Official Azure CLI command pattern to detach a route filter from Microsoft peering (stops prefix advertisements once detached)."
  value       = "az network express-route peering update --circuit-name ${var.existing_circuit_name} -g ${var.resource_group_name} --name MicrosoftPeering --remove routeFilter"
}
