output "lab_mode" {
  description = "Shows which optional resource groups are enabled by your flags."
  value = {
    enable_network        = var.enable_network
    enable_route_server   = var.enable_network && var.enable_route_server
    enable_bgp_connection = var.enable_network && var.enable_route_server && var.enable_bgp_connection
  }
}

output "route_server_subnet_id" {
  description = "Resource ID of RouteServerSubnet when enable_network is true."
  value       = var.enable_network ? azurerm_subnet.route_server[0].id : null
}

output "route_server_id" {
  description = "Resource ID of Azure Route Server when deployed."
  value       = var.enable_network && var.enable_route_server ? azurerm_route_server.hub[0].id : null
}

output "route_server_asn" {
  description = "Fixed Autonomous System Number used by Azure Route Server."
  value       = 65515
}

output "bgp_connection_id" {
  description = "Resource ID of the example NVA BGP connection when enabled."
  value       = var.enable_network && var.enable_route_server && var.enable_bgp_connection ? azurerm_route_server_bgp_connection.nva[0].id : null
}

output "next_step_cli_hint" {
  description = "Run this Azure CLI command after deployment to retrieve virtualRouterIps for your NVA BGP configuration."
  value       = "az network routeserver show --resource-group ${var.resource_group_name} --name ${var.route_server_name} --query '{asn:virtualRouterAsn, ips:virtualRouterIps, b2b:allowBranchToBranchTraffic, pref:hubRoutingPreference}'"
}
