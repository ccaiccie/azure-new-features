# Safe-by-default feature flags: all default to false so a default terraform apply
# creates zero billable managers, pools, static CIDRs, or associated VNets.

variable "enable_network_manager" {
  description = "Create the Resource Group and Azure Virtual Network Manager instance."
  type        = bool
  default     = false
}

variable "enable_ipam_pool" {
  description = "Create the root IPAM pool (requires enable_network_manager = true)."
  type        = bool
  default     = false
}

variable "enable_child_pool" {
  description = "Create a child IPAM pool under the root pool (requires enable_ipam_pool = true)."
  type        = bool
  default     = false
}

variable "enable_static_cidr" {
  description = "Create a static CIDR reservation in the root pool for on-premises or unsupported resources."
  type        = bool
  default     = false
}

variable "enable_vnet_association" {
  description = "Create a demo VNet (with zero NICs) associated to the active IPAM pool."
  type        = bool
  default     = false
}

# Naming and region settings

variable "location" {
  description = "Primary Azure region for the resource group, network manager, and IPAM pools."
  type        = string
  default     = "eastus"
}

variable "vnet_location" {
  description = "Azure region for the optional demo VNet (can differ from pool region for cross-region association)."
  type        = string
  default     = "westus2"
}

variable "resource_group_name" {
  description = "Name of the lab resource group."
  type        = string
  default     = "rg-avnm-ipam-lab"
}

variable "network_manager_name" {
  description = "Name of the Azure Virtual Network Manager instance."
  type        = string
  default     = "vnm-ipam-lab"
}

variable "root_pool_name" {
  description = "Name of the root IPAM pool."
  type        = string
  default     = "ipam-pool-root"
}

variable "root_pool_prefixes" {
  description = "IPv4/IPv6 CIDR blocks assigned to the root IPAM pool."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "child_pool_name" {
  description = "Name of the optional child IPAM pool."
  type        = string
  default     = "ipam-pool-prod-west"
}

variable "child_pool_prefixes" {
  description = "CIDR subset assigned to the optional child IPAM pool (must fall within root_pool_prefixes)."
  type        = list(string)
  default     = ["10.0.16.0/20"]
}

variable "static_cidr_name" {
  description = "Name of the optional static CIDR reservation."
  type        = string
  default     = "static-onprem-hq"
}

variable "static_cidr_prefixes" {
  description = "Static CIDR prefixes reserved for on-premises or unsupported Azure resources."
  type        = list(string)
  default     = ["10.0.0.0/22"]
}

variable "vnet_name" {
  description = "Name of the optional demo Virtual Network (no NICs attached)."
  type        = string
  default     = "vnet-ipam-spoke-demo"
}

variable "vnet_ip_count" {
  description = "Number of IP addresses to request from the IPAM pool as a string (e.g., '256' for a /24)."
  type        = string
  default     = "256"
}
