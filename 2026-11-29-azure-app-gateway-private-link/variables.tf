variable "location" {
  description = "Azure region for the lab resources."
  type        = string
  default     = "eastus"
}

variable "prefix" {
  description = "Short name prefix. Keep short because Application Gateway name + Private Link configuration name must not exceed 70 characters."
  type        = string
  default     = "ntlab-agwpl"

  validation {
    condition     = length(var.prefix) <= 24
    error_message = "Keep prefix at 24 characters or fewer so the combined Application Gateway name and Private Link configuration name stay well within Azure's 70-character limit."
  }
}

variable "enable_application_gateway" {
  description = "Safety flag (default false). Set to true ONLY when you are ready to provision a billable Application Gateway v2, Standard Public IP, and Private Link configuration."
  type        = bool
  default     = false
}

variable "enable_private_endpoint" {
  description = "Safety flag (default false). Set to true along with enable_application_gateway = true to provision a billable consumer Private Endpoint."
  type        = bool
  default     = false
}

variable "is_manual_connection" {
  description = "Set to true to test the manual Private Endpoint approval workflow (for example, cross-subscription or cross-Entra-tenant without RBAC on the gateway)."
  type        = bool
  default     = false
}

variable "block_public_inbound" {
  description = "When true, adds an NSG rule on the Application Gateway subnet denying inbound Internet traffic on listener port 80 while keeping Azure GatewayManager (65200-65535) and AzureLoadBalancer allowed."
  type        = bool
  default     = false
}

variable "sku_name" {
  description = "Application Gateway v2 SKU name (Standard_v2 or WAF_v2)."
  type        = string
  default     = "Standard_v2"

  validation {
    condition     = contains(["Standard_v2", "WAF_v2"], var.sku_name)
    error_message = "Private Link requires an Application Gateway v2 SKU: Standard_v2 or WAF_v2."
  }
}

variable "provider_vnet_cidr" {
  description = "Address space for the provider VNet hosting Application Gateway and the dedicated Private Link subnet."
  type        = string
  default     = "10.20.0.0/16"
}

variable "appgw_subnet_cidr" {
  description = "Dedicated Application Gateway subnet (/24 recommended for v2 autoscaling and maintenance)."
  type        = string
  default     = "10.20.1.0/24"
}

variable "privatelink_subnet_cidr" {
  description = "Dedicated Private Link subnet (must be separate from the Application Gateway subnet)."
  type        = string
  default     = "10.20.2.0/27"
}

variable "consumer_vnet_cidr" {
  description = "Address space for the consumer VNet hosting the Private Endpoint (no VNet peering required)."
  type        = string
  default     = "10.30.0.0/16"
}

variable "consumer_pe_subnet_cidr" {
  description = "Subnet in the consumer VNet for the Private Endpoint NIC."
  type        = string
  default     = "10.30.1.0/27"
}
