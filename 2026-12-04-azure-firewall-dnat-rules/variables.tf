variable "location" {
  description = "Azure region for all resources when opted in."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Placeholder resource group name."
  type        = string
  default     = "rg-dnat-rules-demo"
}

variable "vnet_name" {
  description = "Placeholder virtual network name."
  type        = string
  default     = "vnet-dnat-rules-demo"
}

variable "vnet_address_space" {
  description = "RFC 5737 documentation-range address space for the demo virtual network."
  type        = list(string)
  default     = ["192.0.2.0/24"]
}

variable "firewall_subnet_prefix" {
  description = "AzureFirewallSubnet CIDR prefix (minimum /26 required by Azure Firewall)."
  type        = string
  default     = "192.0.2.0/26"
}

variable "workload_subnet_name" {
  description = "Workload subnet name."
  type        = string
  default     = "snet-workload-demo"
}

variable "workload_subnet_prefix" {
  description = "Workload subnet CIDR prefix using RFC 5737 documentation range."
  type        = string
  default     = "192.0.2.64/26"
}

variable "public_ip_name" {
  description = "Azure Firewall Standard static public IP name."
  type        = string
  default     = "pip-azfw-dnat-demo"
}

variable "firewall_name" {
  description = "Azure Firewall resource name."
  type        = string
  default     = "azfw-dnat-demo"
}

variable "firewall_sku_tier" {
  description = "Azure Firewall SKU tier (Basic, Standard, or Premium)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.firewall_sku_tier)
    error_message = "firewall_sku_tier must be Basic, Standard, or Premium."
  }
}

variable "firewall_policy_name" {
  description = "Azure Firewall Policy resource name."
  type        = string
  default     = "afwp-dnat-demo"
}

variable "rule_collection_group_name" {
  description = "Rule collection group name inside the Azure Firewall Policy."
  type        = string
  default     = "DefaultDnatRuleCollectionGroup"
}

variable "rule_collection_group_priority" {
  description = "Rule collection group priority (100-65000)."
  type        = number
  default     = 200
}

variable "dnat_collection_name" {
  description = "DNAT rule collection name."
  type        = string
  default     = "rc-dnat-web-demo"
}

variable "dnat_collection_priority" {
  description = "DNAT rule collection priority (100-65000)."
  type        = number
  default     = 200
}

variable "dnat_rule_name" {
  description = "Individual DNAT rule name."
  type        = string
  default     = "dnat-https-app-demo"
}

variable "dnat_source_addresses" {
  description = "Specific trusted source CIDR(s) allowed to reach the DNAT rule. Wildcards (* or 0.0.0.0/0) are rejected."
  type        = list(string)
  default     = ["198.51.100.10/32"]

  validation {
    condition = length(var.dnat_source_addresses) > 0 && alltrue([
      for addr in var.dnat_source_addresses :
      !contains(["*", "0.0.0.0/0", "::/0"], trimspace(addr))
    ])
    error_message = "dnat_source_addresses must contain specific trusted source CIDRs and must not use a wildcard (*, 0.0.0.0/0, or ::/0)."
  }
}

variable "dnat_destination_address_placeholder" {
  description = "RFC 5737 placeholder public IP used when enable_public_ip is false."
  type        = string
  default     = "203.0.113.10"
}

variable "dnat_destination_port" {
  description = "Single destination port exposed on the firewall public IP."
  type        = string
  default     = "443"
}

variable "dnat_translated_address" {
  description = "Private backend target address (RFC 5737 documentation placeholder)."
  type        = string
  default     = "192.0.2.70"
}

variable "dnat_translated_port" {
  description = "Backend target port after DNAT translation."
  type        = string
  default     = "8443"
}

variable "dnat_protocols" {
  description = "Allowed transport protocols for the DNAT rule (TCP or UDP)."
  type        = list(string)
  default     = ["TCP"]
}

variable "route_table_name" {
  description = "Route table name for the workload subnet default route."
  type        = string
  default     = "rt-workload-to-azfw-demo"
}

# Safety opt-in flags: ALL default to false so terraform apply creates ZERO billable resources.
variable "enable_resource_group" {
  description = "Set true to create the Azure Resource Group."
  type        = bool
  default     = false
}

variable "enable_network" {
  description = "Set true to create the Virtual Network and subnets."
  type        = bool
  default     = false
}

variable "enable_public_ip" {
  description = "Set true to create the Standard Static Public IP (bills per hour)."
  type        = bool
  default     = false
}

variable "enable_firewall_policy" {
  description = "Set true to create the Azure Firewall Policy."
  type        = bool
  default     = false
}

variable "enable_firewall" {
  description = "Set true to create the Azure Firewall (bills per deployment hour plus data processed)."
  type        = bool
  default     = false
}

variable "enable_dnat_rule_collection" {
  description = "Set true to create the Rule Collection Group containing the DNAT rule collection."
  type        = bool
  default     = false
}

variable "enable_backend_route" {
  description = "Set true to create the workload subnet default route (0.0.0.0/0) pointing to the firewall private IP."
  type        = bool
  default     = false
}
