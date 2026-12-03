variable "enable_vnet" {
  description = "Set to true to create the resource group, BYO VNet, and node subnets. Defaults to false (zero billable resources)."
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Set to true (with enable_vnet = true) to create a Standard NAT Gateway and public IP associated with the node subnet."
  type        = bool
  default     = false
}

variable "enable_udr" {
  description = "Set to true (with enable_vnet = true) to create a route table with a 0.0.0.0/0 -> VirtualAppliance route associated with the node subnet."
  type        = bool
  default     = false
}

variable "enable_aks_overlay" {
  description = "Set to true (with enable_vnet = true) to create an Azure CNI Overlay AKS cluster. Defaults to false (zero billable resources)."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for optional lab resources."
  type        = string
  default     = "eastus2"
}

variable "name_prefix" {
  description = "Prefix for optional Azure lab resource names."
  type        = string
  default     = "aks-overlay-lab"
}

variable "vnet_cidr" {
  description = "BYO VNet address space (must not overlap AKS reserved ranges 169.254.0.0/16, 192.0.2.0/24, 172.30.0.0/16, 172.31.0.0/16)."
  type        = string
  default     = "10.224.0.0/16"
}

variable "node_subnet_cidr" {
  description = "VNet subnet CIDR for AKS nodes only (pods use the separate overlay CIDR)."
  type        = string
  default     = "10.224.0.0/24"
}

variable "secondary_pool_subnet_cidr" {
  description = "Optional dedicated subnet CIDR in the same VNet for an additional node pool."
  type        = string
  default     = "10.224.1.0/24"
}

variable "pod_cidr" {
  description = "Separate overlay pod CIDR (each node is assigned a /24 slice). Default in AKS is 10.244.0.0/16."
  type        = string
  default     = "192.168.0.0/16"
}

variable "service_cidr" {
  description = "Kubernetes service address range (must be smaller than /12 and non-overlapping)."
  type        = string
  default     = "10.0.0.0/16"
}

variable "dns_service_ip" {
  description = "Kubernetes DNS service IP inside service_cidr (never the first IP in service_cidr)."
  type        = string
  default     = "10.0.0.10"
}

variable "outbound_type" {
  description = "Documented AKS outbound type: loadBalancer, userAssignedNATGateway, or userDefinedRouting."
  type        = string
  default     = "loadBalancer"

  validation {
    condition     = contains(["loadBalancer", "userAssignedNATGateway", "userDefinedRouting"], var.outbound_type)
    error_message = "outbound_type must be one of loadBalancer, userAssignedNATGateway, or userDefinedRouting."
  }
}

variable "nva_private_ip" {
  description = "Placeholder private IP of a firewall or NVA when enable_udr = true."
  type        = string
  default     = "10.224.250.4"
}

variable "node_count" {
  description = "Initial node count for the default system node pool when enable_aks_overlay = true."
  type        = number
  default     = 2
}

variable "node_vm_size" {
  description = "VM size for the optional AKS node pool."
  type        = string
  default     = "Standard_D2s_v3"
}

variable "max_pods_per_node" {
  description = "Maximum pods per node (Azure CNI Overlay defaults to 250; min 10 with >=3 nodes per pool)."
  type        = number
  default     = 250

  validation {
    condition     = var.max_pods_per_node >= 10 && var.max_pods_per_node <= 250
    error_message = "max_pods_per_node must be between 10 and 250."
  }
}
