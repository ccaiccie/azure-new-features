variable "enable_resource_group" {
  description = "Opt-in flag to create the Azure Resource Group. Defaults to false for zero-cost safety."
  type        = bool
  default     = false
}

variable "enable_vnet" {
  description = "Opt-in flag to create the Virtual Network and delegated Application Gateway subnet. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_nsg" {
  description = "Opt-in flag to create and associate a restrictive private-deployment NSG (no GatewayManager inbound, DenyAll outbound). Requires enable_vnet = true."
  type        = bool
  default     = false
}

variable "enable_route_table" {
  description = "Opt-in flag to create and associate a Route Table overriding 0.0.0.0/0 to a VirtualAppliance next hop. Requires enable_vnet = true."
  type        = bool
  default     = false
}

variable "enable_application_gateway" {
  description = "Opt-in flag to create the billable Application Gateway v2 resource. Requires enable_vnet = true and enable_private_frontend = true."
  type        = bool
  default     = false
}

variable "enable_private_frontend" {
  description = "Opt-in flag to configure a private-only frontend IP configuration on Application Gateway v2 without creating a public IP resource."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for optional lab resources."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the Resource Group when enable_resource_group is true."
  type        = string
  default     = "rg-appgw-private-lab"
}

variable "vnet_name" {
  description = "Name of the Virtual Network."
  type        = string
  default     = "vnet-appgw-private-lab"
}

variable "vnet_address_space" {
  description = "Address space for the Virtual Network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "appgw_subnet_name" {
  description = "Name of the dedicated Application Gateway subnet (delegated to Microsoft.Network/applicationGateways)."
  type        = string
  default     = "snet-appgw-private"
}

variable "appgw_subnet_prefix" {
  description = "CIDR prefix for the dedicated Application Gateway subnet."
  type        = string
  default     = "10.10.4.0/24"
}

variable "backend_subnet_name" {
  description = "Name of the private backend subnet."
  type        = string
  default     = "snet-backend"
}

variable "backend_subnet_prefix" {
  description = "CIDR prefix for the private backend subnet."
  type        = string
  default     = "10.10.10.0/24"
}

variable "appgw_name" {
  description = "Name of the Application Gateway v2 resource."
  type        = string
  default     = "appgw-private-lab"
}

variable "appgw_sku_name" {
  description = "Application Gateway v2 SKU name (Standard_v2 or WAF_v2)."
  type        = string
  default     = "Standard_v2"

  validation {
    condition     = contains(["Standard_v2", "WAF_v2"], var.appgw_sku_name)
    error_message = "appgw_sku_name must be Standard_v2 or WAF_v2."
  }
}

variable "appgw_sku_tier" {
  description = "Application Gateway v2 SKU tier (Standard_v2 or WAF_v2)."
  type        = string
  default     = "Standard_v2"

  validation {
    condition     = contains(["Standard_v2", "WAF_v2"], var.appgw_sku_tier)
    error_message = "appgw_sku_tier must be Standard_v2 or WAF_v2."
  }
}

variable "appgw_private_frontend_ip" {
  description = "Static private frontend IP address inside appgw_subnet_prefix."
  type        = string
  default     = "10.10.4.10"
}

variable "backend_private_ip" {
  description = "Example private backend IP address in the backend or peered VNet."
  type        = string
  default     = "10.10.10.4"
}

variable "nva_next_hop_ip" {
  description = "Example hub Network Virtual Appliance IP address for the optional 0.0.0.0/0 UDR."
  type        = string
  default     = "10.20.1.4"
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    lab     = "azure-appgw-private-deployment"
    managed = "terraform"
  }
}
