variable "location" {
  description = "Azure region for all lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group for the lab."
  type        = string
  default     = "rg-azfw-webcat-lab"
}

variable "policy_name" {
  description = "Name of the Azure Firewall Premium policy."
  type        = string
  default     = "afwp-webcat-premium-lab"
}

variable "rule_collection_group_name" {
  description = "Name of the Firewall Policy Rule Collection Group."
  type        = string
  default     = "rcg-webcat-exceptions-lab"
}

variable "source_address_prefixes" {
  description = "Source CIDR prefixes matched by the sample application rules (RFC 5737 documentation range by default)."
  type        = list(string)
  default     = ["192.0.2.0/24"]
}

variable "allowed_exception_fqdns" {
  description = "FQDNs explicitly allowed at priority 100 before the SocialNetworking deny rule at priority 200."
  type        = list(string)
  default     = ["www.linkedin.com"]
}

variable "denied_web_categories" {
  description = "Azure Firewall web categories denied at priority 200 (PascalCase API names matching official web categories)."
  type        = list(string)
  default     = ["SocialNetworking"]
}

variable "enable_resource_group" {
  description = "Opt-in flag to create the Azure Resource Group. Defaults to false so apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_firewall_policy" {
  description = "Opt-in flag to create the Azure Firewall Premium policy. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_rule_collection_group" {
  description = "Opt-in flag to create the web-categories Rule Collection Group (priority 100 LinkedIn allow, priority 200 SocialNetworking deny). Requires enable_firewall_policy = true."
  type        = bool
  default     = false
}

variable "enable_log_analytics" {
  description = "Opt-in flag to create a Log Analytics workspace for AZFWApplicationRule queries. Billable per GB ingested."
  type        = bool
  default     = false
}

variable "enable_firewall_instance" {
  description = "Opt-in flag to create an Azure Firewall Premium instance, VNet, AzureFirewallSubnet, and Standard Public IP. WARNING: Azure Firewall bills per deployment hour plus data processed. Keep false unless actively testing."
  type        = bool
  default     = false
}
