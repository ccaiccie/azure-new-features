variable "enable_lab_network" {
  description = "Opt-in flag to create the lab Resource Group, VNet, Subnet, and NSG. Defaults to false (zero resources created)."
  type        = bool
  default     = false
}

variable "enable_custom_deny_rule" {
  description = "Opt-in flag to add a custom outbound deny rule (TCP 443 to RFC 5737 test prefix) so you can compare custom vs default NSG matches. Requires enable_lab_network = true."
  type        = bool
  default     = false
}

variable "enable_lab_vm" {
  description = "Opt-in flag to create a billable NIC (no public IP) and small Linux VM for running IP flow verify tests. Requires enable_lab_network = true."
  type        = bool
  default     = false
}

variable "enable_network_watcher" {
  description = "Opt-in flag to explicitly create a Network Watcher resource in the lab resource group (only needed if your subscription opted out of automatic Network Watcher enablement). Requires enable_lab_network = true."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for optional lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the sandbox resource group."
  type        = string
  default     = "rg-ipflow-lab"
}

variable "vnet_name" {
  description = "Name of the lab virtual network."
  type        = string
  default     = "vnet-ipflow-lab"
}

variable "vnet_address_space" {
  description = "Address space for the lab virtual network."
  type        = list(string)
  default     = ["10.0.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the lab subnet."
  type        = string
  default     = "snet-ipflow-lab"
}

variable "subnet_address_prefixes" {
  description = "Address prefixes for the lab subnet."
  type        = list(string)
  default     = ["10.0.0.0/24"]
}

variable "nsg_name" {
  description = "Name of the lab network security group."
  type        = string
  default     = "nsg-ipflow-lab"
}

variable "vm_name" {
  description = "Name of the optional lab virtual machine."
  type        = string
  default     = "vm-ipflow-lab"
}

variable "vm_size" {
  description = "VM size if enable_lab_vm is set to true."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Linux administrator username for the optional lab VM."
  type        = string
  default     = "azurelab"
}

variable "admin_ssh_public_key" {
  description = "SSH public key string used when enable_lab_vm = true. Leave empty when enable_lab_vm = false."
  type        = string
  default     = ""
}

variable "custom_deny_destination_prefix" {
  description = "RFC 5737 documentation prefix used by the optional custom outbound deny rule."
  type        = string
  default     = "198.51.100.0/24"
}
