variable "location" {
  description = "Azure region for the sandbox resource group and Standard SKU Public IP."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the isolated sandbox resource group for this lab."
  type        = string
  default     = "rg-azure-dns-alias-lab"
}

variable "dns_zone_name" {
  description = "Dedicated non-production public DNS zone name. NEVER use a production domain here."
  type        = string
  default     = "lab-alias-example.com"
}

variable "record_ttl" {
  description = "TTL in seconds configured on the Azure DNS alias record sets."
  type        = number
  default     = 300
}

variable "same_zone_target_ip" {
  description = "Illustrative IPv4 address for the same-zone target A record (server)."
  type        = string
  default     = "10.10.10.10"
}

variable "enable_dns_zone" {
  description = "Master safety flag. Defaults to false so terraform apply creates zero billable resources."
  type        = bool
  default     = false
}

variable "enable_public_ip_alias" {
  description = "When true (with enable_dns_zone = true), creates a Standard SKU Public IP and an alias A record (web01)."
  type        = bool
  default     = false
}

variable "enable_same_zone_alias" {
  description = "When true (with enable_dns_zone = true), creates a target A record (server) and a same-zone alias A record (test)."
  type        = bool
  default     = false
}

variable "enable_apex_alias" {
  description = "When true (with enable_dns_zone = true and enable_public_ip_alias = true), creates a zone apex (@) alias A record pointing to the Standard SKU Public IP."
  type        = bool
  default     = false
}
