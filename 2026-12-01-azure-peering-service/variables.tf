variable "enable_resource_group" {
  description = "Opt-in gate: create the Azure resource group. Defaults to false so apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_peering_service" {
  description = "Opt-in gate: create the Microsoft.Peering/peeringServices resource via AzAPI. Requires enable_resource_group = true and a real Peering Service partner."
  type        = bool
  default     = false
}

variable "enable_peering_service_prefix" {
  description = "Opt-in gate: register a Microsoft.Peering/peeringServices/prefixes child resource. Requires enable_peering_service = true, a real public IPv4 prefix, and a partner-issued prefix key."
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "Name of the resource group for the Azure Peering Service connection."
  type        = string
  default     = "rg-peering-service-lab"
}

variable "location" {
  description = "Azure region for the resource group and Peering Service metadata resource."
  type        = string
  default     = "eastus"
}

variable "peering_service_name" {
  description = "Logical name for the Azure Peering Service connection."
  type        = string
  default     = "ps-branch-lab-01"
}

variable "peering_service_location" {
  description = "Customer metro/state location from `az peering service location list` (for US locations, state-level filtering applies per official docs)."
  type        = string
  default     = "Virginia"
}

variable "peering_service_provider" {
  description = "Participating Peering Service partner name from `az peering service provider list`."
  type        = string
  default     = "REPLACE_WITH_PARTNER_NAME"
}

variable "provider_primary_peering_location" {
  description = "Partner primary peering location closest to the customer network (must have at least two redundant sessions per official docs)."
  type        = string
  default     = "REPLACE_WITH_PRIMARY_LOCATION"
}

variable "provider_backup_peering_location" {
  description = "Optional partner backup peering location for disaster recovery. Leave empty to fail over to the public internet."
  type        = string
  default     = ""
}

variable "prefix_resource_name" {
  description = "Resource name for the Peering Service prefix child resource."
  type        = string
  default     = "prefix-branch-01"
}

variable "public_ipv4_prefix" {
  description = "Public IPv4 prefix allocated by your partner or owned by your org (RFC 5737 documentation range used as a safe placeholder; never use private ranges in production)."
  type        = string
  default     = "203.0.113.0/24"
}

variable "peering_service_prefix_key" {
  description = "Partner-issued Peering Service prefix key (UUID). Provide via environment variable or local terraform.tfvars; never commit real keys."
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
  sensitive   = true
}

variable "tags" {
  description = "Resource tags applied when resources are opted in."
  type        = map(string)
  default = {
    environment = "lab"
    topic       = "azure-peering-service"
    managed_by  = "terraform"
  }
}
