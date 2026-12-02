variable "enable_network_foundation" {
  description = "Opt-in flag to create the resource group, virtual network, and subnet. Defaults to false so apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_route_table_demo" {
  description = "Opt-in flag to create the custom UDR route table (0.0.0.0/0 -> VirtualAppliance 10.0.0.5) and associate it with the subnet. Requires enable_network_foundation = true."
  type        = bool
  default     = false
}

variable "enable_test_vms" {
  description = "Opt-in flag to create billable test VMs (myVM at 10.0.0.4 and myNVA at 10.0.0.5) with no public IPs. Requires enable_network_foundation = true. Defaults to false."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group."
  type        = string
  default     = "rg-nw-nexthop-lab"
}

variable "vnet_name" {
  description = "Name of the virtual network."
  type        = string
  default     = "vnet-nexthop-lab"
}

variable "vnet_address_space" {
  description = "Address space for the virtual network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the workload subnet."
  type        = string
  default     = "snet-workload"
}

variable "subnet_prefix" {
  description = "Address prefix for the workload subnet."
  type        = string
  default     = "10.0.0.0/24"
}

variable "vm_private_ip" {
  description = "Static private IP for the source test VM."
  type        = string
  default     = "10.0.0.4"
}

variable "nva_private_ip" {
  description = "Static private IP for the simulated NVA VM."
  type        = string
  default     = "10.0.0.5"
}

variable "vm_size" {
  description = "VM SKU when enable_test_vms = true."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Linux admin username when enable_test_vms = true."
  type        = string
  default     = "labadmin"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for the test VMs when enable_test_vms = true. Supply via TF_VAR_admin_ssh_public_key; never commit real keys."
  type        = string
  default     = ""
  sensitive   = true
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    lab   = "azure-nw-next-hop"
    owner = "network-technician-lab"
  }
}
