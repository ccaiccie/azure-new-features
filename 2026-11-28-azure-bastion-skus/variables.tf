variable "location" {
  description = "Azure region for the lab. Default eastus2 supports Azure Bastion Developer as well as Basic, Standard, and Premium."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Resource group name for the Azure Bastion SKU lab."
  type        = string
  default     = "rg-bastion-skus-lab"
}

variable "vnet_name" {
  description = "Virtual network name."
  type        = string
  default     = "vnet-bastion-lab"
}

variable "vnet_address_space" {
  description = "Address space for the lab virtual network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "workload_subnet_prefix" {
  description = "Subnet prefix for sample workload VMs."
  type        = string
  default     = "10.10.1.0/24"
}

variable "bastion_subnet_prefix" {
  description = "Subnet prefix for AzureBastionSubnet. Dedicated SKUs require /26 or larger."
  type        = string
  default     = "10.10.2.0/26"
}

variable "enable_bastion" {
  description = "OPT-IN FLAG (default false). Set to true only when you are ready to deploy Azure Bastion. COST WARNING: Basic, Standard, and Premium SKUs bill hourly until deleted, plus outbound data after 5 GB/month."
  type        = bool
  default     = false
}

variable "bastion_sku" {
  description = "Azure Bastion SKU when enable_bastion is true: Developer (free, select regions), Basic, Standard, or Premium."
  type        = string
  default     = "Developer"

  validation {
    condition     = contains(["Developer", "Basic", "Standard", "Premium"], var.bastion_sku)
    error_message = "bastion_sku must be one of: Developer, Basic, Standard, Premium."
  }
}

variable "bastion_name" {
  description = "Name of the Azure Bastion host."
  type        = string
  default     = "bas-skus-lab"
}

variable "bastion_scale_units" {
  description = "Number of scale units (2 to 50). Configurable on Standard and Premium only; Basic is fixed at 2."
  type        = number
  default     = 2

  validation {
    condition     = var.bastion_scale_units >= 2 && var.bastion_scale_units <= 50
    error_message = "bastion_scale_units must be between 2 and 50."
  }
}

variable "enable_private_only" {
  description = "Deploy without a public IP address. Supported on Premium SKU only."
  type        = bool
  default     = false
}

variable "enable_tunneling" {
  description = "Enable native client support (tunneling). Supported on Standard and Premium SKUs only."
  type        = bool
  default     = false
}

variable "enable_ip_connect" {
  description = "Enable IP-based connection. Supported on Standard and Premium SKUs only."
  type        = bool
  default     = false
}

variable "enable_shareable_link" {
  description = "Enable shareable links. Supported on Standard and Premium SKUs only."
  type        = bool
  default     = false
}

variable "enable_file_copy" {
  description = "Enable file copy via native client. Supported on Standard and Premium SKUs only."
  type        = bool
  default     = false
}

variable "enable_session_recording" {
  description = "Enable graphical session recording. Supported on Premium SKU only."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to all resources."
  type        = map(string)
  default = {
    environment = "lab"
    topic       = "azure-bastion-skus"
  }
}
