variable "location" {
  description = "Azure region where resources would be deployed if enabled."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group for the Firewall Basic lab."
  type        = string
  default     = "rg-azfw-basic-lab"
}

variable "vnet_name" {
  description = "Name of the virtual network containing AzureFirewallSubnet, AzureFirewallManagementSubnet, and Workload-SN."
  type        = string
  default     = "vnet-azfw-basic-lab"
}

variable "vnet_address_space" {
  description = "Address space for the lab virtual network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "firewall_subnet_prefix" {
  description = "Prefix for AzureFirewallSubnet (minimum /26 required)."
  type        = string
  default     = "10.0.0.0/26"
}

variable "management_subnet_prefix" {
  description = "Prefix for AzureFirewallManagementSubnet (minimum /26, mandatory for Basic SKU)."
  type        = string
  default     = "10.0.1.0/26"
}

variable "workload_subnet_prefix" {
  description = "Prefix for the workload subnet routed through Azure Firewall Basic."
  type        = string
  default     = "10.0.2.0/24"
}

variable "firewall_name" {
  description = "Name of the Azure Firewall Basic resource."
  type        = string
  default     = "afw-basic-lab"
}

variable "firewall_policy_name" {
  description = "Name of the Basic tier Azure Firewall Policy."
  type        = string
  default     = "afwp-basic-lab"
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    environment = "lab"
    workload    = "azure-firewall-basic"
    managed_by  = "terraform"
  }
}

# ==============================================================================
# SAFE-BY-DEFAULT OPT-IN FLAGS (all default to false -> 0 billable resources)
# ==============================================================================

variable "enable_network_foundation" {
  description = "Set to true to create the Resource Group, Virtual Network, and required subnets."
  type        = bool
  default     = false
}

variable "enable_firewall_policy" {
  description = "Set to true to create the Basic Firewall Policy and sample rule collection group (requires enable_network_foundation = true)."
  type        = bool
  default     = false
}

variable "enable_firewall_basic" {
  description = "COST WARNING: Set to true to deploy Azure Firewall Basic and its two Standard Public IPs (data + management). Requires enable_network_foundation and enable_firewall_policy."
  type        = bool
  default     = false
}

variable "enable_workload_udr" {
  description = "Set to true to create and associate the 0.0.0.0/0 User Defined Route on Workload-SN pointing to the Firewall private IP (requires enable_firewall_basic = true)."
  type        = bool
  default     = false
}
