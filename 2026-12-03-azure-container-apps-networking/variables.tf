variable "location" {
  type        = string
  description = "Azure region for optional lab resources."
  default     = "eastus"
}

variable "resource_group_name" {
  type        = string
  description = "Name of the Azure resource group."
  default     = "rg-aca-net-lab"
}

variable "vnet_name" {
  type        = string
  description = "Name of the custom Virtual Network."
  default     = "vnet-aca-net-lab"
}

variable "vnet_address_space" {
  type        = list(string)
  description = "Address space for the custom VNet (matches official custom-VNet example 10.0.0.0/16)."
  default     = ["10.0.0.0/16"]
}

variable "infrastructure_subnet_prefix" {
  type        = string
  description = "Dedicated infrastructure subnet CIDR (Workload profiles minimum is /27; official example uses /23)."
  default     = "10.0.0.0/23"
}

variable "firewall_subnet_prefix" {
  type        = string
  description = "CIDR for optional AzureFirewallSubnet (/26 or larger required)."
  default     = "10.0.2.0/26"
}

variable "app_gateway_subnet_prefix" {
  type        = string
  description = "CIDR for optional Application Gateway subnet."
  default     = "10.0.3.0/24"
}

variable "environment_name" {
  type        = string
  description = "Name of the Azure Container Apps Workload profiles environment."
  default     = "cae-aca-net-lab"
}

variable "internal_only" {
  type        = bool
  description = "When true, deploys an Internal Container Apps environment with an Azure internal load balancer."
  default     = true
}

variable "container_app_name" {
  type        = string
  description = "Name of the sample Container App."
  default     = "ca-quickstart-lab"
}

# ---------------------------------------------------------------------------
# Safety flags: ALL default to false so apply creates ZERO billable resources
# ---------------------------------------------------------------------------

variable "enable_resource_group" {
  type        = bool
  description = "Set true to create the Azure Resource Group (default false)."
  default     = false
}

variable "enable_vnet" {
  type        = bool
  description = "Set true to create the custom VNet and dedicated infrastructure subnet (requires enable_resource_group)."
  default     = false
}

variable "enable_environment" {
  type        = bool
  description = "Set true to create the Container Apps Workload profiles environment (requires enable_vnet)."
  default     = false
}

variable "enable_container_app" {
  type        = bool
  description = "Set true to deploy the sample Container App (requires enable_environment)."
  default     = false
}

variable "enable_firewall" {
  type        = bool
  description = "Set true to deploy optional Azure Firewall and 0.0.0.0/0 UDR (billable; requires enable_vnet)."
  default     = false
}

variable "enable_app_gateway" {
  type        = bool
  description = "Set true to deploy optional Application Gateway with WAF_v2 (billable; requires enable_vnet)."
  default     = false
}
