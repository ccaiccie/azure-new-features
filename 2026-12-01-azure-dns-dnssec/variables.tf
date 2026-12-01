variable "enable_resource_group" {
  description = "Opt-in flag to create the lab Azure Resource Group. Defaults to false (zero billable resources)."
  type        = bool
  default     = false
}

variable "enable_parent_dns_zone" {
  description = "Opt-in flag to create the parent Azure Public DNS zone. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_child_dns_zone" {
  description = "Opt-in flag to create a delegated child Azure Public DNS zone (e.g., secure.example.test) for parent/child DS testing."
  type        = bool
  default     = false
}

variable "enable_sample_a_record" {
  description = "Opt-in flag to create a sample RFC 5737 documentation A record (203.0.113.10) in the parent zone."
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group for the DNSSEC lab."
  type        = string
  default     = "rg-azure-dns-dnssec-lab"
}

variable "location" {
  description = "Azure region for the Resource Group metadata (Azure Public DNS zones are global)."
  type        = string
  default     = "eastus"
}

variable "parent_zone_name" {
  description = "Non-production test domain for the parent Azure Public DNS zone. Do not use a production domain."
  type        = string
  default     = "dnssec-lab.example.com"
}

variable "child_zone_label" {
  description = "Subdomain label for the optional child Azure Public DNS zone (e.g., 'secure' for secure.<parent_zone_name>)."
  type        = string
  default     = "secure"
}

variable "sample_record_name" {
  description = "Record name for the optional sample A record."
  type        = string
  default     = "server1"
}

variable "sample_record_ipv4" {
  description = "RFC 5737 TEST-NET-3 documentation IPv4 address for the optional sample A record."
  type        = string
  default     = "203.0.113.10"
}

variable "tags" {
  description = "Resource tags applied to lab resources when opted in."
  type        = map(string)
  default = {
    lab     = "azure-public-dns-dnssec"
    managed = "terraform"
    env     = "non-production"
  }
}
