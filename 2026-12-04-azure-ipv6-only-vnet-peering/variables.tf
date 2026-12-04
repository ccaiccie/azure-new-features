variable "location" {
  description = "Azure region for all lab resources."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the resource group for the IPv6-only VNet peering lab."
  type        = string
  default     = "rg-ipv6-peering-lab"
}

variable "enable_resource_group" {
  description = "Set to true to create the Azure Resource Group. Defaults to false (safe-by-default)."
  type        = bool
  default     = false
}

variable "enable_vnets" {
  description = "Set to true to create two dual-stack VNets with overlapping IPv4 and unique IPv6 prefixes. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_ipv6_only_peering" {
  description = "Set to true to create bidirectional IPv6-only VNet peerings (requires AllowVnetIPv6OnlyPeering registered in your subscription and enable_vnets = true)."
  type        = bool
  default     = false
}

variable "enable_test_vms" {
  description = "Set to true to create two optional dual-stack Linux test VMs (billable) for TCP over IPv6 validation. Requires enable_vnets = true."
  type        = bool
  default     = false
}

variable "vnet1_name" {
  description = "Name of the first dual-stack virtual network."
  type        = string
  default     = "vnet-contoso-east"
}

variable "vnet2_name" {
  description = "Name of the second dual-stack virtual network (overlapping IPv4, unique IPv6)."
  type        = string
  default     = "vnet-acquired-east"
}

variable "overlapping_ipv4_cidr" {
  description = "Shared RFC 1918 IPv4 address space intentionally reused in both VNets to demonstrate IPv6-only peering."
  type        = string
  default     = "10.1.0.0/16"
}

variable "overlapping_ipv4_subnet_cidr" {
  description = "Shared IPv4 subnet prefix inside both VNets."
  type        = string
  default     = "10.1.1.0/24"
}

variable "vnet1_ipv6_cidr" {
  description = "Unique /48 IPv6 ULA address space for VNet 1 (must not overlap with VNet 2)."
  type        = string
  default     = "fd00:db8:1::/48"
}

variable "vnet1_ipv6_subnet_cidr" {
  description = "Unique /64 IPv6 subnet prefix for VNet 1."
  type        = string
  default     = "fd00:db8:1:1::/64"
}

variable "vnet2_ipv6_cidr" {
  description = "Unique /48 IPv6 ULA address space for VNet 2 (must not overlap with VNet 1)."
  type        = string
  default     = "fd00:db8:2::/48"
}

variable "vnet2_ipv6_subnet_cidr" {
  description = "Unique /64 IPv6 subnet prefix for VNet 2."
  type        = string
  default     = "fd00:db8:2:1::/64"
}

variable "vm_size" {
  description = "Azure VM size used only when enable_test_vms = true."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Admin username for optional test VMs."
  type        = string
  default     = "azurelab"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for optional test VMs. Supply your own key in terraform.tfvars only when enable_test_vms = true."
  type        = string
  default     = ""
}
