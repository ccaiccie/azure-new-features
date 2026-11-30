variable "location" {
  description = "Azure region for optional lab resources."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the Resource Group created when enable_network_foundation is true."
  type        = string
  default     = "rg-accelnet-lab"
}

variable "vnet_name" {
  description = "Name of the Virtual Network created when enable_network_foundation is true."
  type        = string
  default     = "vnet-accelnet-lab"
}

variable "vnet_address_space" {
  description = "Address space for the lab Virtual Network."
  type        = list(string)
  default     = ["10.42.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the workload subnet."
  type        = string
  default     = "snet-workloads"
}

variable "subnet_prefix" {
  description = "CIDR prefix for the workload subnet."
  type        = string
  default     = "10.42.1.0/24"
}

variable "nic_name" {
  description = "Name of the optional Network Interface."
  type        = string
  default     = "nic-accelnet-lab-01"
}

variable "vm_name" {
  description = "Name of the optional Linux VM."
  type        = string
  default     = "vm-accelnet-lab-01"
}

variable "vm_size" {
  description = "Supported Azure VM size for Accelerated Networking (2+ vCPUs, e.g. Standard_D2s_v5)."
  type        = string
  default     = "Standard_D2s_v5"
}

variable "admin_username" {
  description = "Admin username for the optional Linux VM."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key for the optional Linux VM. Required only when enable_test_vm = true."
  type        = string
  default     = ""
}

# ---------------------------------------------------------------------------
# Safe-by-default opt-in flags (ALL default to false -> zero resources created)
# ---------------------------------------------------------------------------

variable "enable_network_foundation" {
  description = "Opt-in flag to create the Resource Group, VNet, and Subnet. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_accelerated_nic" {
  description = "Opt-in flag to create the azurerm_network_interface with Accelerated Networking. Requires enable_network_foundation = true. Defaults to false."
  type        = bool
  default     = false
}

variable "accelerated_networking_enabled" {
  description = "Sets accelerated_networking_enabled on azurerm_network_interface (azurerm 4.x)."
  type        = bool
  default     = true
}

variable "ip_forwarding_enabled" {
  description = "Sets ip_forwarding_enabled on azurerm_network_interface (true only for NVA/routing scenarios)."
  type        = bool
  default     = false
}

variable "enable_test_vm" {
  description = "BILLABLE OPT-IN: creates an Ubuntu 22.04 LTS VM and managed OS disk attached to the NIC. Requires enable_network_foundation = true, enable_accelerated_nic = true, and ssh_public_key. Defaults to false."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    lab     = "azure-accelerated-networking"
    managed = "terraform"
  }
}
