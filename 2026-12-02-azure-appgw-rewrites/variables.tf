variable "enable_lab_network" {
  description = "Opt-in flag to create the lab resource group, VNet, dedicated Application Gateway subnet, and Static Standard Public IP. Defaults to false so terraform apply creates zero billable resources."
  type        = bool
  default     = false
}

variable "enable_app_gateway" {
  description = "Opt-in flag to create the Application Gateway v2 instance with sample header and URL rewrite rules. Requires enable_lab_network = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_path_based_reroute" {
  description = "Opt-in flag to switch the lab routing rule from Basic to PathBasedRouting with Re-evaluate path map (reroute = true) on a conditional URL rewrite rule. Defaults to false."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the isolated lab deployment."
  type        = string
  default     = "eastus2"
}

variable "prefix" {
  description = "Short naming prefix for lab resources."
  type        = string
  default     = "appgw-rw-lab"
}

variable "sku_name" {
  description = "Application Gateway v2 SKU name (Standard_v2 or WAF_v2). Rewrites are only supported on v2 SKUs."
  type        = string
  default     = "Standard_v2"

  validation {
    condition     = contains(["Standard_v2", "WAF_v2"], var.sku_name)
    error_message = "sku_name must be Standard_v2 or WAF_v2 because HTTP header and URL rewrites require Application Gateway v2."
  }
}

variable "sku_tier" {
  description = "Application Gateway v2 SKU tier (must match sku_name: Standard_v2 or WAF_v2)."
  type        = string
  default     = "Standard_v2"

  validation {
    condition     = contains(["Standard_v2", "WAF_v2"], var.sku_tier)
    error_message = "sku_tier must be Standard_v2 or WAF_v2."
  }
}

variable "vnet_address_space" {
  description = "RFC 1918 address space for the isolated lab VNet."
  type        = string
  default     = "10.42.0.0/16"
}

variable "appgw_subnet_prefix" {
  description = "Dedicated subnet CIDR for Application Gateway v2 (must not contain other resource types)."
  type        = string
  default     = "10.42.1.0/24"
}

variable "backend_fqdn" {
  description = "Placeholder backend FQDN for the non-production lab pool."
  type        = string
  default     = "backend.example.com"
}

variable "rewrite_public_host" {
  description = "Public hostname used when demonstrating response Location header rewriting."
  type        = string
  default     = "app.example.com"
}

variable "tags" {
  description = "Tags applied to opt-in lab resources."
  type        = map(string)
  default = {
    environment = "lab"
    topic       = "azure-appgw-rewrites"
    managed_by  = "terraform"
  }
}
