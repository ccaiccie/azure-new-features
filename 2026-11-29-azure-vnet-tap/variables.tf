variable "location" {
  description = "Azure region supported by Virtual Network TAP public preview (for example: eastus, eastus2, westus3, centralus, westeurope, uksouth)."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group for the Virtual Network TAP lab."
  type        = string
  default     = "rg-vnet-tap-lab"
}

variable "vnet_address_space" {
  description = "Address space for the lab virtual network."
  type        = list(string)
  default     = ["10.40.0.0/16"]
}

variable "workload_subnet_prefix" {
  description = "Subnet CIDR for the monitored source virtual machine."
  type        = string
  default     = "10.40.1.0/24"
}

variable "collector_subnet_prefix" {
  description = "Subnet CIDR for the packet collector virtual machine and optional internal load balancer."
  type        = string
  default     = "10.40.2.0/24"
}

variable "enable_source_vm" {
  description = "Set to true to create the monitored Linux source VM and NIC. False by default to avoid compute charges."
  type        = bool
  default     = false
}

variable "enable_collector" {
  description = "Set to true to create the collector Linux VM, collector NIC, and optional Standard Internal Load Balancer. False by default so a default apply creates zero billable collector resources."
  type        = bool
  default     = false
}

variable "collector_use_ilb" {
  description = "When enable_collector is true, set to true to target a Standard Internal Load Balancer frontend IP instead of a single collector NIC."
  type        = bool
  default     = false
}

variable "enable_vnet_tap" {
  description = "Set to true to create the Virtual Network TAP resource (and NIC TAP configuration when enable_source_vm is also true). False by default so a default apply creates zero billable TAP resources."
  type        = bool
  default     = false
}

variable "tap_vxlan_port" {
  description = "Destination UDP port for VXLAN-encapsulated mirrored packets. Official default is 4789."
  type        = number
  default     = 4789
}

variable "vm_size" {
  description = "Non-v6 VM SKU for source and collector VMs (official public preview limitation: v6 VM SKUs are not supported as source VMs)."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "admin_username" {
  description = "Linux admin username for lab VMs."
  type        = string
  default     = "nettech"
}

variable "ssh_public_key" {
  description = "SSH public key for Linux VMs when enable_source_vm or enable_collector is true."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Resource tags applied to lab resources."
  type        = map(string)
  default = {
    lab     = "azure-vnet-tap"
    managed = "terraform"
  }
}
