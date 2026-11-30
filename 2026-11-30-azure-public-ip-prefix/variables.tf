variable "enable_resource_group" {
  description = "Safety gate: set to true only when you are ready to create the Azure Resource Group."
  type        = bool
  default     = false
}

variable "enable_public_ip_prefix" {
  description = "Safety gate (billable): set to true (with enable_resource_group = true) to create an Azure Public IP Prefix."
  type        = bool
  default     = false
}

variable "enable_derived_public_ip" {
  description = "Safety gate: set to true (with enable_public_ip_prefix = true) to derive a static Standard SKU Public IP from the prefix."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the resource group, prefix, and derived public IP (must be identical per official docs)."
  type        = string
  default     = "westus2"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group."
  type        = string
  default     = "rg-pip-prefix-lab"
}

variable "prefix_name" {
  description = "Name of the Azure Public IP Prefix resource."
  type        = string
  default     = "pip-prefix-lab"
}

variable "prefix_length" {
  description = "CIDR mask length. Official IPv4 sizes: 28 (16 IPs), 29 (8 IPs), 30 (4 IPs), 31 (2 IPs). IPv6: 124, 125, 126, 127."
  type        = number
  default     = 30

  validation {
    condition     = contains([28, 29, 30, 31, 124, 125, 126, 127], var.prefix_length)
    error_message = "prefix_length must be an official Microsoft-owned size: 28-31 (IPv4) or 124-127 (IPv6)."
  }
}

variable "ip_version" {
  description = "IP version for the prefix and derived IP: IPv4 or IPv6."
  type        = string
  default     = "IPv4"

  validation {
    condition     = contains(["IPv4", "IPv6"], var.ip_version)
    error_message = "ip_version must be IPv4 or IPv6."
  }
}

variable "zones" {
  description = "Optional Availability Zones list (e.g., [\"1\", \"2\", \"3\"] for zone-redundant, [\"2\"] for zonal, or null for region default)."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "derived_public_ip_name" {
  description = "Name of the static Standard SKU Public IP derived from the prefix."
  type        = string
  default     = "pip-from-prefix-01"
}

variable "tags" {
  description = "Resource tags applied to created Azure resources."
  type        = map(string)
  default = {
    lab         = "2026-11-30-azure-public-ip-prefix"
    managed_by  = "terraform"
    environment = "learning"
  }
}
