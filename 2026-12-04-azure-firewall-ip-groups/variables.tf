variable "subscription_id" {
  description = "Placeholder Azure subscription ID. Replace only if you intentionally opt in."
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "location" {
  description = "Azure region for the resource group, IP Groups, and Firewall Policy."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group for the safe policy-only lab."
  type        = string
  default     = "rg-azfw-ipgroups-lab"
}

variable "firewall_policy_name" {
  description = "Name of the Azure Firewall Policy (policy-only; no Azure Firewall resource is created)."
  type        = string
  default     = "afwp-ipgroups-lab"
}

# Safe-by-default opt-in flags: every flag defaults to false so `terraform apply`
# creates zero resources unless a student explicitly opts in.
variable "enable_resource_group" {
  description = "Set to true to create the Azure Resource Group."
  type        = bool
  default     = false
}

variable "enable_ip_groups" {
  description = "Set to true to create the Azure Firewall IP Groups (requires enable_resource_group = true)."
  type        = bool
  default     = false
}

variable "enable_firewall_policy" {
  description = "Set to true to create the Azure Firewall Policy (requires enable_resource_group = true)."
  type        = bool
  default     = false
}

variable "enable_rule_collection_group" {
  description = "Set to true to create the Firewall Policy Rule Collection Group (requires enable_ip_groups and enable_firewall_policy = true)."
  type        = bool
  default     = false
}

# Documentation-only RFC 5737 prefixes (192.0.2.0/24, 198.51.100.0/24, 203.0.113.0/24).
# Validation blocks reject wildcards (* or 0.0.0.0/0).
variable "branch_office_cidrs" {
  description = "RFC 5737 sample prefixes for branch offices (inline cidrs pattern)."
  type        = list(string)
  default = [
    "192.0.2.0/26",
    "192.0.2.64/26",
    "192.0.2.128-192.0.2.143"
  ]

  validation {
    condition = alltrue([
      for c in var.branch_office_cidrs :
      c != "*" && c != "0.0.0.0/0" && c != "::/0" && length(trimspace(c)) > 0
    ])
    error_message = "Wildcards (*, 0.0.0.0/0, ::/0) and blank entries are rejected. Use specific documentation prefixes."
  }
}

variable "shared_services_cidrs" {
  description = "RFC 5737 sample prefixes for shared backend services (inline cidrs pattern)."
  type        = list(string)
  default = [
    "198.51.100.10",
    "198.51.100.64/26"
  ]

  validation {
    condition = alltrue([
      for c in var.shared_services_cidrs :
      c != "*" && c != "0.0.0.0/0" && c != "::/0" && length(trimspace(c)) > 0
    ])
    error_message = "Wildcards (*, 0.0.0.0/0, ::/0) and blank entries are rejected. Use specific documentation prefixes."
  }
}

variable "partner_ingress_cidrs" {
  description = "RFC 5737 sample prefixes managed via standalone azurerm_ip_group_cidr resources (never mixed with inline cidrs)."
  type        = set(string)
  default = [
    "203.0.113.10/32",
    "203.0.113.64/28"
  ]

  validation {
    condition = alltrue([
      for c in var.partner_ingress_cidrs :
      c != "*" && c != "0.0.0.0/0" && c != "::/0" && length(trimspace(c)) > 0
    ])
    error_message = "Wildcards (*, 0.0.0.0/0, ::/0) and blank entries are rejected. Use specific documentation prefixes."
  }
}

variable "tags" {
  description = "Tags applied to created resources."
  type        = map(string)
  default = {
    lab     = "azure-firewall-ip-groups"
    managed = "terraform"
  }
}
