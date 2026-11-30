variable "location" {
  description = "Azure region that supports Internet routing preference (see Microsoft Learn regional availability list)."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group to create when enable_resource_group is true."
  type        = string
  default     = "rg-routing-pref-lab"
}

variable "name_prefix" {
  description = "Prefix applied to public IP and prefix resource names."
  type        = string
  default     = "rp-lab"
}

variable "enable_resource_group" {
  description = "Set to true to create the Azure Resource Group. Defaults to false (safe-by-default)."
  type        = bool
  default     = false
}

variable "enable_public_ip_internet" {
  description = "Set to true to create a Standard zone-redundant IPv4 Public IP with RoutingPreference=Internet. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_public_ip_microsoft" {
  description = "Set to true to create a Standard zone-redundant IPv4 Public IP using the default Microsoft global network routing. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_public_ip_prefix" {
  description = "Set to true to create an optional Standard IPv4 Public IP Prefix (/31). Defaults to false."
  type        = bool
  default     = false
}

variable "public_ip_prefix_length" {
  description = "CIDR prefix length for the optional Public IP Prefix (31 = 2 IPv4 addresses, smallest block)."
  type        = number
  default     = 31

  validation {
    condition     = var.public_ip_prefix_length >= 28 && var.public_ip_prefix_length <= 31
    error_message = "Choose a lab-safe IPv4 prefix_length between 28 and 31."
  }
}

variable "zones" {
  description = "Availability zones for zone-redundant Standard Public IPs (required for Internet routing preference)."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "tags" {
  description = "Resource tags applied to created Azure resources."
  type        = map(string)
  default = {
    lab     = "azure-routing-preference"
    managed = "terraform"
  }
}
