variable "location" {
  description = "Azure region for optional lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Resource group name when enable_resource_group is true."
  type        = string
  default     = "rg-azfw-snat-lab"
}

variable "firewall_policy_name" {
  description = "Azure Firewall Policy name when enable_firewall_policy is true."
  type        = string
  default     = "afwp-snat-private-ranges-lab"
}

variable "firewall_policy_sku" {
  description = "Azure Firewall Policy SKU (Standard, Premium, or Basic)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.firewall_policy_sku)
    error_message = "firewall_policy_sku must be Basic, Standard, or Premium."
  }
}

# ---------------------------------------------------------------------------
# SAFETY FLAGS: ALL DEFAULT TO FALSE
# Running terraform apply with defaults creates ZERO Azure resources.
# ---------------------------------------------------------------------------

variable "enable_resource_group" {
  description = "Set to true to create the lab resource group. Defaults to false (safe)."
  type        = bool
  default     = false
}

variable "enable_firewall_policy" {
  description = "Set to true (along with enable_resource_group) to create the Azure Firewall Policy. Defaults to false (safe)."
  type        = bool
  default     = false
}

variable "enable_hub_network" {
  description = "Set to true to create the sample hub VNet (AzureFirewallSubnet and RouteServerSubnet). Defaults to false (safe)."
  type        = bool
  default     = false
}

variable "enable_azure_firewall" {
  description = "Set to true to deploy an hourly-billed Azure Firewall associated with the Firewall Policy. Defaults to false (safe)."
  type        = bool
  default     = false
}

variable "enable_route_server" {
  description = "Set to true to deploy an hourly-billed Azure Route Server (prerequisite for VNet auto-learn SNAT). Defaults to false (safe)."
  type        = bool
  default     = false
}

# ---------------------------------------------------------------------------
# SNAT PRIVATE IP RANGE SETTINGS (applied on azurerm_firewall_policy)
# ---------------------------------------------------------------------------

variable "snat_private_ip_ranges" {
  description = <<-EOT
    Custom private_ip_ranges list for azurerm_firewall_policy (applies to network rules only).
    Include "IANAPrivateRanges" when adding custom prefixes if you want to retain IANA RFC 1918 defaults.
    Official special values:
      ["0.0.0.0/0"]           = never SNAT network-rule traffic (no direct Internet routing)
      ["255.255.255.255/32"]  = always SNAT network-rule traffic regardless of destination
    Leave null to use Azure Firewall defaults (IANA RFC 1918 and RFC 6598).
  EOT
  type        = list(string)
  default     = ["IANAPrivateRanges", "198.51.100.0/24"]
}

variable "auto_learn_private_ranges_enabled" {
  description = <<-EOT
    Enable auto-learn SNAT routes on the Firewall Policy (refreshes every 30 minutes).
    Official prerequisite: requires Azure Route Server in the same VNet (or a secured vHub).
    Defaults to false until Route Server is deployed and associated.
  EOT
  type        = bool
  default     = false
}

variable "hub_vnet_address_space" {
  description = "Hub VNet CIDR used only when enable_hub_network is true."
  type        = list(string)
  default     = ["10.200.0.0/16"]
}

variable "azure_firewall_subnet_prefix" {
  description = "AzureFirewallSubnet CIDR (minimum /26) used only when enable_hub_network is true."
  type        = string
  default     = "10.200.1.0/26"
}

variable "route_server_subnet_prefix" {
  description = "RouteServerSubnet CIDR (minimum /27) used only when enable_hub_network is true."
  type        = string
  default     = "10.200.2.0/27"
}
