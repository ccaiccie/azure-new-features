variable "location" {
  description = "Azure region for the optional resource group and virtual networks."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the optional lab resource group."
  type        = string
  default     = "rg-pdns-vnet-links-lab"
}

variable "private_dns_zone_name" {
  description = "Private DNS zone name used in the documentation-safe lab."
  type        = string
  default     = "corp.internal.example"
}

variable "registration_vnet_name" {
  description = "Name of the VNet linked with auto-registration enabled."
  type        = string
  default     = "vnet-pdns-reg-lab"
}

variable "registration_vnet_cidr" {
  description = "RFC 1918 CIDR block for the registration VNet."
  type        = string
  default     = "10.40.0.0/16"
}

variable "resolution_vnet_name" {
  description = "Name of the second VNet linked for resolution only (registration disabled)."
  type        = string
  default     = "vnet-pdns-res-lab"
}

variable "resolution_vnet_cidr" {
  description = "RFC 1918 CIDR block for the resolution-only VNet."
  type        = string
  default     = "10.41.0.0/16"
}

variable "enable_network_base" {
  description = "Opt-in flag: create the resource group and two RFC 1918 virtual networks (default false = zero resources)."
  type        = bool
  default     = false
}

variable "enable_private_dns_zone" {
  description = "Opt-in flag: create the Azure Private DNS zone (requires enable_network_base = true)."
  type        = bool
  default     = false
}

variable "enable_registration_link" {
  description = "Opt-in flag: create the virtual network link with registration_enabled = true."
  type        = bool
  default     = false
}

variable "enable_resolution_link" {
  description = "Opt-in flag: create the second virtual network link with registration_enabled = false."
  type        = bool
  default     = false
}

variable "enable_sample_a_record" {
  description = "Opt-in flag: create a static RFC 1918 A record in the Private DNS zone for resolution testing."
  type        = bool
  default     = false
}

variable "resolution_link_policy" {
  description = "Resolution policy on the resolution-only VNet link (Default or NxDomainRedirect; NxDomainRedirect applies to Private Link zones)."
  type        = string
  default     = "Default"

  validation {
    condition     = contains(["Default", "NxDomainRedirect"], var.resolution_link_policy)
    error_message = "resolution_link_policy must be either Default or NxDomainRedirect."
  }
}

variable "tags" {
  description = "Common tags applied to optional lab resources."
  type        = map(string)
  default = {
    lab     = "azure-private-dns-vnet-links"
    managed = "terraform"
  }
}
