variable "location" {
  description = "Azure region for both the parent (base) and child firewall policies. Official rule: parent and child policies must reside in the same region."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group created when enable_resource_group is true."
  type        = string
  default     = "rg-azfw-policy-hierarchy-lab"
}

variable "policy_sku" {
  description = "Azure Firewall Policy SKU (Basic, Standard, or Premium). Standard supports parent/child inheritance and full Threat Intelligence modes."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.policy_sku)
    error_message = "policy_sku must be Basic, Standard, or Premium."
  }
}

variable "parent_policy_name" {
  description = "Name of the security-team base (parent) Azure Firewall Policy."
  type        = string
  default     = "afwp-base-security-eastus"
}

variable "child_policy_name" {
  description = "Name of the application-team child Azure Firewall Policy that inherits from the parent."
  type        = string
  default     = "afwp-child-salesapp-eastus"
}

variable "parent_threat_intel_mode" {
  description = "Threat Intelligence mode on the parent policy (Off, Alert, or Deny). Default Alert demonstrates the official Alert-only to Alert-and-deny child override."
  type        = string
  default     = "Alert"

  validation {
    condition     = contains(["Off", "Alert", "Deny"], var.parent_threat_intel_mode)
    error_message = "parent_threat_intel_mode must be Off, Alert, or Deny."
  }
}

variable "child_threat_intel_mode" {
  description = "Threat Intelligence mode on the child policy. Must be equal to or stricter than the parent mode (cannot weaken or disable)."
  type        = string
  default     = "Deny"

  validation {
    condition     = contains(["Off", "Alert", "Deny"], var.child_threat_intel_mode)
    error_message = "child_threat_intel_mode must be Off, Alert, or Deny."
  }
}

variable "parent_ti_allowlist_ips" {
  description = "RFC 5737 documentation IPs in the parent policy Threat Intelligence allowlist."
  type        = list(string)
  default     = ["192.0.2.10"]
}

variable "child_ti_allowlist_ips" {
  description = "Additional RFC 5737 documentation IPs appended by the child policy to the inherited Threat Intelligence allowlist."
  type        = list(string)
  default     = ["198.51.100.20"]
}

variable "child_dnat_public_ip" {
  description = "Placeholder RFC 5737 destination IP used in the child-only DNAT rule collection example (NAT collections are not inherited)."
  type        = string
  default     = "203.0.113.10"
}

variable "child_dnat_translated_ip" {
  description = "Placeholder RFC 5737 backend target IP for the child-only DNAT rule collection example."
  type        = string
  default     = "192.0.2.50"
}

variable "firewall_vnet_address_space" {
  description = "Address space for the optional firewall VNet (only used if enable_firewall_instance is true). Uses RFC 5737 documentation space by default."
  type        = list(string)
  default     = ["198.51.100.0/24"]
}

variable "firewall_subnet_prefix" {
  description = "Prefix for AzureFirewallSubnet (minimum /26, only used if enable_firewall_instance is true)."
  type        = string
  default     = "198.51.100.0/26"
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    lab   = "azure-firewall-policy-hierarchy"
    owner = "network-technician-lab"
  }
}

# ---------------------------------------------------------------------------
# Safe-by-default opt-in flags (all default to false = zero resources created)
# ---------------------------------------------------------------------------

variable "enable_resource_group" {
  description = "Set true to create the lab resource group."
  type        = bool
  default     = false
}

variable "enable_parent_policy" {
  description = "Set true to create the parent (base) Azure Firewall Policy. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_child_policy" {
  description = "Set true to create the child Azure Firewall Policy inheriting from the parent via base_policy_id. Requires enable_parent_policy = true."
  type        = bool
  default     = false
}

variable "enable_parent_rule_collection_group" {
  description = "Set true to create the parent policy's rule collection group (org-mandated network and application rules). Requires enable_parent_policy = true."
  type        = bool
  default     = false
}

variable "enable_child_rule_collection_group" {
  description = "Set true to create the child policy's rule collection group (child network, child application, and child-only DNAT collection). Requires enable_child_policy = true."
  type        = bool
  default     = false
}

variable "enable_firewall_instance" {
  description = "BILLABLE HOURLY RESOURCE. Leave false unless you explicitly want to deploy an Azure Firewall instance, public IP, and VNet associated with the child policy."
  type        = bool
  default     = false
}
