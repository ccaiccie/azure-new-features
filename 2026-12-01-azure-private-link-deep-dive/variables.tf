# Safe-by-default feature flags:
# Leave all flags false for a zero-cost terraform plan / apply walkthrough.

variable "enable_foundation" {
  description = "When true, creates the lab Resource Group, Virtual Network, and Private Endpoint subnet."
  type        = bool
  default     = false
}

variable "enable_storage_account" {
  description = "When true (with enable_foundation = true), creates a GPv2 Azure Storage account skeleton."
  type        = bool
  default     = false
}

variable "enable_private_endpoint" {
  description = "When true (with foundation + storage enabled), creates a billable Azure Private Endpoint for the Storage blob subresource."
  type        = bool
  default     = false
}

variable "enable_private_dns_zone" {
  description = "When true (with foundation enabled), creates the billable privatelink.blob.core.windows.net Private DNS zone, VNet link, and Private DNS zone group."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the optional lab resources."
  type        = string
  default     = "eastus"
}

variable "name_prefix" {
  description = "Short alphanumeric prefix for lab resource names."
  type        = string
  default     = "pllab"

  validation {
    condition     = can(regex("^[a-z0-9]{3,10}$", var.name_prefix))
    error_message = "name_prefix must be 3 to 10 lowercase letters or digits."
  }
}

variable "vnet_address_space" {
  description = "Address space for the consumer Virtual Network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "endpoint_subnet_prefix" {
  description = "Subnet prefix dedicated to Private Endpoints."
  type        = list(string)
  default     = ["10.10.2.0/24"]
}

variable "pe_network_policies" {
  description = "Subnet private_endpoint_network_policies setting: Disabled, Enabled, NetworkSecurityGroupEnabled, or RouteTableEnabled."
  type        = string
  default     = "Disabled"

  validation {
    condition = contains(
      ["Disabled", "Enabled", "NetworkSecurityGroupEnabled", "RouteTableEnabled"],
      var.pe_network_policies
    )
    error_message = "pe_network_policies must be Disabled, Enabled, NetworkSecurityGroupEnabled, or RouteTableEnabled."
  }
}

variable "storage_public_access_enabled" {
  description = "Keep true until private DNS resolution and private endpoint traffic are proven, then set false."
  type        = bool
  default     = true
}

variable "is_manual_connection" {
  description = "Set false for automatic approval when you hold Azure RBAC permissions on the target resource, or true to test the Pending/Manual approval workflow."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Resource tags applied when optional lab resources are enabled."
  type        = map(string)
  default = {
    lab     = "azure-private-link-deep-dive"
    cleanup = "same-day"
  }
}
