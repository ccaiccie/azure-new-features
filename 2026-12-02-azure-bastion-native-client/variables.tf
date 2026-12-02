variable "enable_lab_resources" {
  description = "Master opt-in gate for creating any Azure resources in this lab. Defaults to false so terraform apply creates zero billable resources."
  type        = bool
  default     = false
}

variable "enable_bastion_host" {
  description = "Opt-in gate for creating the Azure Bastion host and its Standard Static Public IP. Hourly pricing starts immediately upon deployment. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_bastion_nsg" {
  description = "Opt-in gate for creating and associating an NSG with the required AzureBastionSubnet rules. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_native_client_support" {
  description = "Enable Native Client Support (tunneling_enabled) on Azure Bastion. Requires Standard or Premium SKU. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_ip_based_connection" {
  description = "Enable IP-based connection (ip_connect_enabled) on Azure Bastion for --target-ip-address targeting. Requires Standard or Premium SKU. Defaults to false."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for optional lab deployment."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Resource group name for optional lab deployment."
  type        = string
  default     = "rg-bastion-native-client-lab"
}

variable "vnet_name" {
  description = "Virtual network name."
  type        = string
  default     = "vnet-bastion-native-lab"
}

variable "vnet_address_space" {
  description = "Virtual network address space."
  type        = list(string)
  default     = ["10.42.0.0/16"]
}

variable "bastion_subnet_prefix" {
  description = "Address prefix for AzureBastionSubnet. Official minimum size is /26 or larger."
  type        = string
  default     = "10.42.1.0/26"
}

variable "workload_subnet_prefix" {
  description = "Address prefix for a sample private workload subnet (no VM is created by this lab)."
  type        = string
  default     = "10.42.2.0/24"
}

variable "bastion_host_name" {
  description = "Azure Bastion host name."
  type        = string
  default     = "bas-native-client-lab"
}

variable "bastion_public_ip_name" {
  description = "Standard Static Public IP name for Azure Bastion."
  type        = string
  default     = "pip-bas-native-client-lab"
}

variable "bastion_sku" {
  description = "Azure Bastion SKU. Native Client Support and IP-based connection require Standard or Premium."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "Premium"], var.bastion_sku)
    error_message = "bastion_sku must be Standard or Premium because Native Client Support requires Standard or higher."
  }
}

variable "bastion_scale_units" {
  description = "Number of Bastion scale units (instances). Minimum 2 on Standard/Premium."
  type        = number
  default     = 2

  validation {
    condition     = var.bastion_scale_units >= 2 && var.bastion_scale_units <= 50
    error_message = "bastion_scale_units must be between 2 and 50."
  }
}

variable "tags" {
  description = "Tags applied to optional lab resources."
  type        = map(string)
  default = {
    lab   = "azure-bastion-native-client"
    owner = "network-technician-lab"
  }
}
