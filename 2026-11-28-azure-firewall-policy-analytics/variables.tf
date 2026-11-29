variable "location" {
  description = "Azure region for the lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group for the lab."
  type        = string
  default     = "rg-azfw-policy-analytics-lab"
}

variable "prefix" {
  description = "Short naming prefix for lab resources."
  type        = string
  default     = "azfwpa"
}

variable "enable_azure_firewall" {
  description = "COST WARNING: Must be explicitly set to true to create a live Azure Firewall (Basic SKU bills ~$0.395/hr + $0.065/GB in East US; partial hours bill as full hours). Defaults to false to prevent unexpected charges."
  type        = bool
  default     = false
}

variable "enable_policy_analytics" {
  description = "COST WARNING: Must be explicitly set to true to enable Policy Analytics on the Firewall Policy ($0.34246/hr, ~$250/mo at 730 hours; partial hours bill as full hours). Defaults to false to prevent unexpected charges."
  type        = bool
  default     = false
}

variable "firewall_sku_tier" {
  description = "Azure Firewall and Policy SKU tier. Basic is the lowest-cost SKU that supports Policy Analytics."
  type        = string
  default     = "Basic"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.firewall_sku_tier)
    error_message = "firewall_sku_tier must be Basic, Standard, or Premium."
  }
}

variable "log_retention_days" {
  description = "Retention in days for the Log Analytics workspace and Policy Analytics insights block."
  type        = number
  default     = 30
}
