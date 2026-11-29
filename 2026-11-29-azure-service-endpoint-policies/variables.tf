variable "location" {
  description = "Azure region for the resource group, VNet, and service endpoint policy."
  type        = string
  default     = "westus2"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group for the lab."
  type        = string
  default     = "rg-sep-lab-westus2"
}

variable "vnet_name" {
  description = "Name of the Azure Virtual Network."
  type        = string
  default     = "vnet-sep-lab"
}

variable "vnet_address_space" {
  description = "Address space for the Virtual Network (RFC 1918 private range)."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the workload subnet where Microsoft.Storage service endpoint is enabled."
  type        = string
  default     = "snet-app"
}

variable "subnet_address_prefixes" {
  description = "Address prefix list for the workload subnet."
  type        = list(string)
  default     = ["10.20.1.0/24"]
}

variable "enable_storage_account" {
  description = "Safe-by-default guard: set to true only when you are ready to create two billable Azure Storage accounts (allowed and denied) for hands-on testing."
  type        = bool
  default     = false
}

variable "enable_service_endpoint_policy" {
  description = "Safe-by-default guard: set to true to create and attach the Azure Virtual Network service endpoint storage policy to the subnet."
  type        = bool
  default     = false
}

variable "allowed_storage_account_name" {
  description = "Globally unique lowercase alphanumeric name (3-24 chars) for the allowed Azure Storage account when enable_storage_account = true."
  type        = string
  default     = "stsepallowlab001"
}

variable "denied_storage_account_name" {
  description = "Globally unique lowercase alphanumeric name (3-24 chars) for the denied Azure Storage account when enable_storage_account = true."
  type        = string
  default     = "stsepdenylab001"
}

variable "extra_allowed_service_resources" {
  description = "Optional additional Azure Resource Manager resource IDs (subscription, resource group, or storage account) to allow-list in the policy definition."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Common tags applied to lab resources."
  type        = map(string)
  default = {
    lab     = "azure-service-endpoint-policies"
    managed = "terraform"
  }
}
