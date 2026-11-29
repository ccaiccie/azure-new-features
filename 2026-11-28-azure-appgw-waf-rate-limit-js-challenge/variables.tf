variable "deploy_application_gateway" {
  type        = bool
  default     = false
  description = <<-EOT
    COST WARNING: Application Gateway WAF_v2 bills per gateway-hour and per capacity unit-hour
    (partial hours are billed as full hours) until the gateway is deleted.
    This defaults to false so running terraform apply will NOT create billable Application Gateway
    resources unless you explicitly set deploy_application_gateway = true.
  EOT
}

variable "location" {
  type        = string
  default     = "eastus"
  description = "Azure region for the lab resources."
}

variable "resource_group_name" {
  type        = string
  default     = "rg-appgw-waf-lab"
  description = "Name of the lab resource group."
}

variable "name_prefix" {
  type        = string
  default     = "wafdemo"
  description = "Short lowercase alphanumeric prefix used for lab resource names (3-10 chars)."
}

variable "waf_mode" {
  type        = string
  default     = "Detection"
  description = "WAF policy mode: start in Detection, tune using logs, then switch to Prevention."

  validation {
    condition     = contains(["Detection", "Prevention"], var.waf_mode)
    error_message = "waf_mode must be either Detection or Prevention."
  }
}

variable "rate_limit_threshold" {
  type        = number
  default     = 100
  description = "Maximum matching requests per client IP within the rate_limit_duration window."

  validation {
    condition     = var.rate_limit_threshold >= 1
    error_message = "rate_limit_threshold must be greater than or equal to 1."
  }
}

variable "rate_limit_duration" {
  type        = string
  default     = "OneMin"
  description = "Rate limit sliding window duration: OneMin or FiveMins."

  validation {
    condition     = contains(["OneMin", "FiveMins"], var.rate_limit_duration)
    error_message = "rate_limit_duration must be OneMin or FiveMins."
  }
}

variable "js_challenge_cookie_expiration_in_minutes" {
  type        = number
  default     = 30
  description = "JavaScript challenge (preview) clearance cookie validity in minutes (5 to 1440)."

  validation {
    condition     = var.js_challenge_cookie_expiration_in_minutes >= 5 && var.js_challenge_cookie_expiration_in_minutes <= 1440
    error_message = "js_challenge_cookie_expiration_in_minutes must be between 5 and 1440."
  }
}

variable "tags" {
  type = map(string)
  default = {
    environment = "lab"
    purpose     = "appgw-waf-rate-limit-js-challenge"
  }
  description = "Tags applied to all lab resources."
}
