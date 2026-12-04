variable "location" {
  description = "Azure region for the optional lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Placeholder resource group name for the lab."
  type        = string
  default     = "rg-waf-tuning-lab-001"
}

variable "waf_policy_name" {
  description = "Name of the Application Gateway WAF policy."
  type        = string
  default     = "wafpol-tuning-lab-001"
}

variable "app_gateway_name" {
  description = "Name of the optional WAF_v2 Application Gateway (billable if enabled)."
  type        = string
  default     = "appgw-waf-tuning-lab-001"
}

variable "enable_resource_group" {
  description = "Set to true only if you explicitly opt in to creating the Azure resource group."
  type        = bool
  default     = false
}

variable "enable_waf_policy" {
  description = "Set to true (along with enable_resource_group) to create the WAF policy."
  type        = bool
  default     = false
}

variable "enable_exclusions" {
  description = "Set to true to attach the narrow per-rule and global exclusion blocks to the WAF policy."
  type        = bool
  default     = false
}

variable "enable_rule_overrides" {
  description = "Set to true to attach the single-rule override example inside the managed rule set."
  type        = bool
  default     = false
}

variable "enable_log_scrubbing" {
  description = "Set to true to enable sensitive data protection (log scrubbing) on the WAF policy."
  type        = bool
  default     = false
}

variable "enable_app_gateway" {
  description = "BILLABLE (hourly WAF_v2 gateway + capacity units). Keep false unless you explicitly opt in and plan to destroy right after testing."
  type        = bool
  default     = false
}

variable "waf_mode" {
  description = "WAF policy mode. Keep Detection while tuning; switch to Prevention only after reviewing logs and adding narrow exclusions."
  type        = string
  default     = "Detection"

  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_mode)
    error_message = "waf_mode must be Detection or Prevention."
  }
}

variable "managed_rule_set_type" {
  description = "Managed rule set type for Application Gateway WAF."
  type        = string
  default     = "Microsoft_DefaultRuleSet"
}

variable "managed_rule_set_version" {
  description = "Managed rule set version (DRS 2.1 is supported across Terraform azurerm and Azure docs; verify DRS 2.2 provider support in your azurerm version before switching)."
  type        = string
  default     = "2.1"
}

variable "max_request_body_size_in_kb" {
  description = "Maximum request body size in KB (excluding multipart file uploads)."
  type        = number
  default     = 128
}

variable "request_body_inspect_limit_in_kb" {
  description = "Maximum request body inspection depth in KB."
  type        = number
  default     = 128
}

variable "file_upload_limit_in_mb" {
  description = "Maximum multipart/form-data file upload size in MB."
  type        = number
  default     = 100
}
