variable "enable_lab" {
  description = "Master safety switch. Keep false so terraform apply creates zero billable Azure resources by default."
  type        = bool
  default     = false
}

variable "enable_peered_vnet" {
  description = "Optional: create a second encrypted virtual network and regional peering (requires enable_lab = true)."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure public region where Virtual Network encryption is generally available (for example, eastus2)."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group for this lab."
  type        = string
  default     = "rg-vnet-encryption-lab"
}

variable "vnet_name" {
  description = "Name of the primary encrypted virtual network."
  type        = string
  default     = "vnet-enc-primary"
}

variable "vnet_address_space" {
  description = "Address space for the primary virtual network (RFC 1918 lab space)."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "subnet_name" {
  description = "Name of the workload subnet in the primary virtual network."
  type        = string
  default     = "snet-workloads"
}

variable "subnet_address_prefixes" {
  description = "Address prefixes for the workload subnet."
  type        = list(string)
  default     = ["10.10.1.0/24"]
}

variable "peered_vnet_name" {
  description = "Name of the optional peered encrypted virtual network."
  type        = string
  default     = "vnet-enc-peer"
}

variable "peered_vnet_address_space" {
  description = "Address space for the optional peered virtual network."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "peered_subnet_address_prefixes" {
  description = "Address prefixes for the optional peered workload subnet."
  type        = list(string)
  default     = ["10.20.1.0/24"]
}

variable "encryption_enforcement" {
  description = "Virtual Network encryption enforcement mode. Per official Azure docs, AllowUnencrypted is the only supported enforcement at general availability; DropUnencrypted is documented as a future enforcement."
  type        = string
  default     = "AllowUnencrypted"

  validation {
    condition     = contains(["AllowUnencrypted", "DropUnencrypted"], var.encryption_enforcement)
    error_message = "encryption_enforcement must be AllowUnencrypted (GA) or DropUnencrypted (future)."
  }
}

variable "tags" {
  description = "Tags applied to created resources."
  type        = map(string)
  default = {
    lab   = "2026-12-03-azure-vnet-encryption"
    owner = "network-technician-lab"
  }
}
