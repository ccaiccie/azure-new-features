variable "create_resource_group" {
  type        = bool
  default     = false
  description = "Set to true only if you want Terraform to create the resource group. Defaults to false so a default apply creates zero resources."
}

variable "enable_custom_ip_prefix" {
  type        = bool
  default     = false
  description = "Safe-by-default switch. Must remain false unless you own a registered public CIDR with a valid RIR ROA (AS 8075 / AS 8070) and signed validation message."
}

variable "enable_public_ip_prefix" {
  type        = bool
  default     = false
  description = "Safe-by-default switch. When true alongside enable_custom_ip_prefix, derives a Standard SKU Public IP Prefix from the Custom IP Prefix. Defaults to false so a default apply creates zero billable prefix resources."
}

variable "resource_group_name" {
  type        = string
  default     = "rg-byoip-lab-westus2"
  description = "Resource group name for the Custom IP Prefix and derived Public IP Prefix."
}

variable "location" {
  type        = string
  default     = "westus2"
  description = "Azure region for the resources. In availability-zone regions, zones must be explicitly specified."
}

variable "custom_ip_prefix_name" {
  type        = string
  default     = "cip-unified-lab-01"
  description = "Name of the azurerm_custom_ip_prefix resource."
}

variable "custom_ip_prefix_cidr" {
  type        = string
  default     = "203.0.113.0/24"
  description = "RFC 5737 documentation placeholder CIDR (/21 to /24 for unified IPv4). Replace ONLY with a customer-owned RIR-registered CIDR when onboarding."
}

variable "zones" {
  type        = list(string)
  default     = ["1", "2", "3"]
  description = "Availability zones. Required in availability-zone regions: specify [\"1\", \"2\", \"3\"] for zone-redundant or a single zone such as [\"1\"]."
}

variable "roa_validity_end_date" {
  type        = string
  default     = "2027-12-31"
  description = "ROA validity end date in YYYY-MM-DD format matching your RIR ROA document."
}

variable "wan_validation_signed_message" {
  type        = string
  default     = ""
  sensitive   = true
  description = "Base64-encoded SHA-256 signed authorization message (<subscription-id>|<cidr>|<yyyymmdd>) required for WAN validation."
}

variable "commissioning_enabled" {
  type        = bool
  default     = false
  description = "Keep false until derived prefixes and workloads are attached and verified. Setting true begins advertisement; reverting true to false stops advertisement."
}

variable "internet_advertising_disabled" {
  type        = bool
  default     = true
  description = "When true alongside commissioning_enabled = true, uses regional commissioning (CommissionedNoInternetAdvertise) so the prefix advertises only within the Azure region before Internet cutover."
}

variable "public_ip_prefix_name" {
  type        = string
  default     = "pipfx-derived-lab-01"
  description = "Name of the derived azurerm_public_ip_prefix resource."
}

variable "public_ip_prefix_length" {
  type        = number
  default     = 28
  description = "Prefix length of the derived Public IP Prefix (for example /28 = 16 addresses carved from a /24 Custom IP Prefix)."
}

variable "tags" {
  type = map(string)
  default = {
    environment = "lab"
    topic       = "azure-custom-ip-prefix"
    managed_by  = "terraform"
  }
  description = "Common tags applied to created resources."
}
