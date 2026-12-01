variable "enable_lab_network" {
  description = "Opt-in flag to create the isolated lab resource group, virtual network, and subnets. Defaults to false (zero resources)."
  type        = bool
  default     = false
}

variable "enable_bastion_host" {
  description = "Opt-in flag to create an Azure Bastion Standard host and Standard static public IP. Requires enable_lab_network = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_shareable_links" {
  description = "Opt-in flag to set shareable_link_enabled = true on the lab Bastion host (Standard/Premium SKU required per official docs). Defaults to false."
  type        = bool
  default     = false
}

variable "enable_demo_vm" {
  description = "Opt-in flag to create a small private-only Linux test VM in the lab VNet (never use for production). Requires enable_lab_network = true and admin_ssh_public_key. Defaults to false."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for optional sandbox lab resources."
  type        = string
  default     = "eastus2"
}

variable "name_prefix" {
  description = "Short prefix for isolated lab resource names."
  type        = string
  default     = "bastion-sl-lab"
}

variable "bastion_sku" {
  description = "Azure Bastion SKU. Official docs require Standard or Premium for Shareable Links (Basic and Developer do not support it)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.bastion_sku)
    error_message = "Per official Microsoft Learn docs, Shareable Links requires the Standard or Premium Bastion SKU."
  }
}

variable "vnet_address_space" {
  description = "CIDR block for the isolated lab virtual network."
  type        = string
  default     = "10.42.0.0/16"
}

variable "bastion_subnet_prefix" {
  description = "CIDR block for AzureBastionSubnet (official docs require /26 or larger)."
  type        = string
  default     = "10.42.1.0/26"
}

variable "workload_subnet_prefix" {
  description = "CIDR block for the private workload subnet."
  type        = string
  default     = "10.42.2.0/24"
}

variable "admin_username" {
  description = "Admin username for the optional lab Linux VM."
  type        = string
  default     = "labadmin"
}

variable "admin_ssh_public_key" {
  description = "SSH public key for the optional lab Linux VM. Provide your own key via terraform.tfvars if enable_demo_vm = true."
  type        = string
  default     = ""
}

variable "vm_size" {
  description = "VM size for the optional isolated lab Linux VM."
  type        = string
  default     = "Standard_B1s"
}

variable "tags" {
  description = "Tags applied to all optional lab resources."
  type        = map(string)
  default = {
    environment = "sandbox-lab"
    topic       = "azure-bastion-shareable-links"
    managed_by  = "terraform"
  }
}
