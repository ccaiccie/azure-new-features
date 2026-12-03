output "zero_cost_guard_status" {
  description = "Shows which optional resources are enabled (all default to false)."
  value = {
    enable_vnet        = var.enable_vnet
    enable_nat_gateway = var.enable_nat_gateway
    enable_udr         = var.enable_udr
    enable_aks_overlay = var.enable_aks_overlay
  }
}

output "planned_ip_architecture" {
  description = "Non-billable IP plan summary for Azure CNI Overlay."
  value = {
    vnet_cidr                  = var.vnet_cidr
    node_subnet_cidr           = var.node_subnet_cidr
    secondary_pool_subnet_cidr = var.secondary_pool_subnet_cidr
    overlay_pod_cidr           = var.pod_cidr
    service_cidr               = var.service_cidr
    dns_service_ip             = var.dns_service_ip
    max_pods_per_node          = var.max_pods_per_node
    outbound_type              = var.outbound_type
    aks_reserved_ranges_avoid  = ["169.254.0.0/16", "192.0.2.0/24", "172.30.0.0/16", "172.31.0.0/16"]
  }
}
