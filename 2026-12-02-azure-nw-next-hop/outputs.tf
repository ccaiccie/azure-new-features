output "safe_by_default_summary" {
  description = "Shows which optional lab components are enabled. All default to false."
  value = {
    enable_network_foundation = var.enable_network_foundation
    enable_route_table_demo   = var.enable_route_table_demo
    enable_test_vms           = var.enable_test_vms
    planned_resource_count    = (local.create_network ? 3 : 0) + (local.create_route_table ? 2 : 0) + (local.create_vms ? 4 : 0)
  }
}

output "resource_group_name" {
  description = "Resource group name if created."
  value       = local.create_network ? azurerm_resource_group.lab[0].name : null
}

output "route_table_id" {
  description = "Custom route table resource ID if created (returned by Next Hop when the UDR wins)."
  value       = local.create_route_table ? azurerm_route_table.custom_udr[0].id : null
}

output "next_hop_cli_example" {
  description = "Documented Azure CLI command to query Next Hop once a VM is deployed."
  value       = "az network watcher show-next-hop -g ${var.resource_group_name} --vm myVM --source-ip ${var.vm_private_ip} --dest-ip 13.107.21.200"
}
