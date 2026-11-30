variable "location" {
  description = "Azure region for optional lab resources."
  type        = string
  default     = "eastus2"
}

variable "prefix" {
  description = "Short naming prefix for lab resources."
  type        = string
  default     = "ntpepol"
}

variable "enable_network_foundation" {
  description = "Opt in to create the resource group, VNet, and private-endpoint subnet. Defaults to false for zero-cost safety."
  type        = bool
  default     = false
}

variable "enable_nsg" {
  description = "Opt in to create and associate an NSG on the private-endpoint subnet (requires enable_network_foundation = true)."
  type        = bool
  default     = false
}

variable "enable_route_table" {
  description = "Opt in to create and associate a UDR route table on the private-endpoint subnet (requires enable_network_foundation = true)."
  type        = bool
  default     = false
}

variable "enable_private_endpoint" {
  description = "Opt in to create a billable Storage Account and Private Endpoint in the subnet (requires enable_network_foundation = true). Defaults to false."
  type        = bool
  default     = false
}

variable "private_endpoint_network_policies" {
  description = "Official azurerm_subnet private_endpoint_network_policies value: Disabled, Enabled, NetworkSecurityGroupEnabled, or RouteTableEnabled."
  type        = string
  default     = "Disabled"

  validation {
    condition = contains(
      ["Disabled", "Enabled", "NetworkSecurityGroupEnabled", "RouteTableEnabled"],
      var.private_endpoint_network_policies
    )
    error_message = "Must be one of: Disabled, Enabled, NetworkSecurityGroupEnabled, RouteTableEnabled."
  }
}

variable "vnet_address_space" {
  description = "Address space for the lab virtual network."
  type        = list(string)
  default     = ["10.42.0.0/16"]
}

variable "pe_subnet_prefix" {
  description = "CIDR prefix for the private endpoint subnet."
  type        = string
  default     = "10.42.1.0/24"
}

variable "client_subnet_prefix" {
  description = "Allowed client subnet CIDR used in the optional NSG inbound rule."
  type        = string
  default     = "10.42.2.0/24"
}

variable "nva_next_hop_ip" {
  description = "Example NVA or firewall private IP used in the optional UDR route."
  type        = string
  default     = "10.42.254.4"
}

variable "storage_account_name" {
  description = "Globally unique lowercase alphanumeric Storage Account name (3-24 chars), only used when enable_private_endpoint = true."
  type        = string
  default     = "ntpepollab000001"

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.storage_account_name))
    error_message = "storage_account_name must be 3 to 24 lowercase letters and digits."
  }
}
