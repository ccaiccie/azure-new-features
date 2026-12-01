variable "enable_network_base" {
  description = "Set to true to create the resource group, virtual network, and private endpoint subnet."
  type        = bool
  default     = false
}

variable "enable_storage_target" {
  description = "Set to true to create a sample Azure Storage Account target for the private endpoint (billable)."
  type        = bool
  default     = false
}

variable "enable_private_dns_zone" {
  description = "Set to true to create the official Azure Private DNS zone and VNet link (billable)."
  type        = bool
  default     = false
}

variable "enable_private_endpoint" {
  description = "Set to true to create the Azure Private Endpoint targeting the blob subresource (billable)."
  type        = bool
  default     = false
}

variable "enable_dns_zone_group" {
  description = "Set to true to attach a private_dns_zone_group block to the Private Endpoint (requires enable_private_endpoint and enable_private_dns_zone)."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for all resources."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group."
  type        = string
  default     = "rg-pe-dns-zone-group-lab"
}

variable "vnet_name" {
  description = "Name of the virtual network."
  type        = string
  default     = "vnet-pe-dns-lab"
}

variable "vnet_address_space" {
  description = "IPv4 CIDR block for the virtual network."
  type        = list(string)
  default     = ["10.42.0.0/16"]
}

variable "pe_subnet_name" {
  description = "Name of the subnet hosting the private endpoint."
  type        = string
  default     = "snet-private-endpoints"
}

variable "pe_subnet_prefix" {
  description = "IPv4 CIDR prefix for the private endpoint subnet."
  type        = string
  default     = "10.42.1.0/24"
}

variable "storage_account_name" {
  description = "Globally unique lowercase alphanumeric name (3-24 chars) for the demo Storage Account."
  type        = string
  default     = "stpednslabdemo001"
}

variable "private_dns_zone_name" {
  description = "Official Azure Private DNS zone name for Azure Storage Blob subresource."
  type        = string
  default     = "privatelink.blob.core.windows.net"
}

variable "private_endpoint_name" {
  description = "Name of the Azure Private Endpoint."
  type        = string
  default     = "pe-blob-dns-lab"
}

variable "dns_zone_group_name" {
  description = "Name of the Private DNS Zone Group on the Private Endpoint."
  type        = string
  default     = "default"
}

variable "tags" {
  description = "Resource tags applied to created Azure resources."
  type        = map(string)
  default = {
    lab     = "azure-pe-dns-zone-groups"
    managed = "terraform"
  }
}
