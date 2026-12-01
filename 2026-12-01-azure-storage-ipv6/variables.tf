variable "enable_resource_group" {
  description = "Opt-in flag to create the lab resource group. Defaults to false so terraform apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_storage_account" {
  description = "Opt-in flag to create a non-production StorageV2 account prepared for IPv6 preview testing. Requires enable_resource_group = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_storage_firewall_rules" {
  description = "Opt-in flag to attach default-deny storage network rules with allowed IP prefixes (no VNet service endpoint rules, since service endpoints do not support IPv6). Requires enable_storage_account = true. Defaults to false."
  type        = bool
  default     = false
}

variable "location" {
  description = "Public Azure region for the lab resource group and StorageV2 account."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the non-production lab resource group."
  type        = string
  default     = "rg-storage-ipv6-lab"
}

variable "storage_account_prefix" {
  description = "Lowercase alphanumeric prefix (3-16 chars) for the StorageV2 account name; a random suffix is appended."
  type        = string
  default     = "stipv6lab"

  validation {
    condition     = can(regex("^[a-z0-9]{3,16}$", var.storage_account_prefix))
    error_message = "storage_account_prefix must be 3 to 16 lowercase letters or digits."
  }
}

variable "account_replication_type" {
  description = "Storage replication type (LRS, GRS, RAGRS, ZRS, GZRS, RAGZRS). LRS keeps lab costs minimal."
  type        = string
  default     = "LRS"
}

variable "allowed_ip_rules" {
  description = "List of client IP addresses or CIDR ranges allowed by the storage firewall when enable_storage_firewall_rules = true. Replace RFC 3849 / RFC 5737 documentation examples with your own lab egress IP before opting in."
  type        = list(string)
  default     = ["203.0.113.10"]
}

variable "tags" {
  description = "Tags applied to created lab resources."
  type        = map(string)
  default = {
    environment = "lab"
    purpose     = "azure-storage-ipv6-preview"
    managed_by  = "terraform"
  }
}
