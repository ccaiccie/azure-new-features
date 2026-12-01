variable "location" {
  description = "Azure region for optional lab resources."
  type        = string
  default     = "eastus"
}

variable "prefix" {
  description = "Short naming prefix for optional lab resources."
  type        = string
  default     = "lbi-lab"
}

variable "tags" {
  description = "Common tags applied to optional lab resources."
  type        = map(string)
  default = {
    environment = "lab"
    purpose     = "azure-load-balancer-insights-study"
    managed_by  = "terraform"
  }
}

# ---------------------------------------------------------------------------
# Safe-by-default opt-in flags (ALL default to false -> 0 billable resources)
# ---------------------------------------------------------------------------

variable "enable_lab_network" {
  description = "Set to true to create the lab Resource Group, Virtual Network, and Subnet."
  type        = bool
  default     = false
}

variable "enable_standard_lb" {
  description = "Set to true (along with enable_lab_network) to create a Standard Public IP, Standard Load Balancer, backend pool, TCP health probe, and load balancing rule."
  type        = bool
  default     = false
}

variable "enable_diagnostic_setting" {
  description = "Set to true (along with enable_standard_lb) to create a Log Analytics workspace and an Azure Monitor Diagnostic Setting routing LoadBalancerHealthEvent and AllMetrics."
  type        = bool
  default     = false
}

variable "enable_metric_alerts" {
  description = "Set to true (along with enable_standard_lb) to create documented Azure Monitor metric alerts for Data Path Availability (VipAvailability), Health Probe Status (DipAvailability), and Failed SNAT Connection Count."
  type        = bool
  default     = false
}

variable "log_retention_days" {
  description = "Retention period in days for the optional Log Analytics workspace."
  type        = number
  default     = 30
}

variable "probe_port" {
  description = "Backend TCP health probe port for the optional Standard Load Balancer."
  type        = number
  default     = 80
}

variable "probe_interval_seconds" {
  description = "Health probe interval in seconds (minimum 5 per official docs; 15 is the CLI/ARM default)."
  type        = number
  default     = 15
}

variable "probe_unhealthy_threshold" {
  description = "Number of consecutive probe failures before marking a backend instance unhealthy."
  type        = number
  default     = 2
}
