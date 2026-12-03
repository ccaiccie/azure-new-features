variable "enable_front_door_profile" {
  description = "Safety switch: set to true only when intentionally deploying a billable Azure Front Door profile. Default false creates zero billable resources."
  type        = bool
  default     = false
}

variable "enable_front_door_endpoint" {
  description = "Safety switch: set to true (with enable_front_door_profile = true) to deploy the Front Door endpoint and route. Default false."
  type        = bool
  default     = false
}

variable "enable_waf_policy" {
  description = "Optional switch: attach a Detection-mode WAF firewall policy and security policy when profile and endpoint are enabled. Default false."
  type        = bool
  default     = false
}

variable "front_door_sku_name" {
  description = "Azure Front Door tier SKU: Standard_AzureFrontDoor or Premium_AzureFrontDoor."
  type        = string
  default     = "Standard_AzureFrontDoor"

  validation {
    condition     = contains(["Standard_AzureFrontDoor", "Premium_AzureFrontDoor"], var.front_door_sku_name)
    error_message = "front_door_sku_name must be Standard_AzureFrontDoor or Premium_AzureFrontDoor."
  }
}

variable "location" {
  description = "Azure region for the resource group metadata (Front Door itself is global)."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group created only when enable_front_door_profile is true."
  type        = string
  default     = "rg-afd-deepdive-lab"
}

variable "profile_name" {
  description = "Name of the Azure Front Door profile."
  type        = string
  default     = "afd-deepdive-lab-profile"
}

variable "endpoint_name" {
  description = "Globally unique Front Door endpoint prefix (max 46 characters)."
  type        = string
  default     = "afd-deepdive-lab-ep"
}

variable "origin_group_name" {
  description = "Name of the origin group holding the two regional origin skeletons."
  type        = string
  default     = "og-web-global"
}

variable "origin_primary_host_name" {
  description = "FQDN of Origin A (e.g., East US web app or placeholder hostname for skeleton study)."
  type        = string
  default     = "origin-eastus.example.com"
}

variable "origin_secondary_host_name" {
  description = "FQDN of Origin B (e.g., West Europe web app or placeholder hostname for skeleton study)."
  type        = string
  default     = "origin-westeurope.example.com"
}

variable "health_probe_path" {
  description = "Application-aware health probe path that must return HTTP 200 OK to HEAD requests."
  type        = string
  default     = "/healthz"
}

variable "health_probe_interval_seconds" {
  description = "Health probe interval in seconds (official default is 30)."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Tags applied to all created lab resources for easy cost tracking and same-day cleanup."
  type        = map(string)
  default = {
    environment = "lab"
    project     = "azure-front-door-deep-dive"
    cleanup     = "same-day-destroy"
  }
}
