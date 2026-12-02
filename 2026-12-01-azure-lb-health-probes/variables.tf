variable "enable_lab" {
  description = "Master opt-in switch. Defaults to false so terraform apply creates zero billable Azure resources."
  type        = bool
  default     = false
}

variable "enable_tcp_probe" {
  description = "Opt in to create a TCP health probe on port 80. Requires enable_lab = true."
  type        = bool
  default     = false
}

variable "enable_http_probe" {
  description = "Opt in to create an HTTP health probe on port 80 with a relative request path. Requires enable_lab = true."
  type        = bool
  default     = false
}

variable "enable_https_probe" {
  description = "Opt in to create an HTTPS health probe on port 443 with a relative request path. Requires enable_lab = true."
  type        = bool
  default     = false
}

variable "enable_lb_rule" {
  description = "Opt in to attach a sample load-balancing rule referencing the HTTP or TCP probe. Requires enable_lab = true and at least one of enable_http_probe or enable_tcp_probe."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the sandbox lab resources (used only when enable_lab = true)."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Dedicated sandbox resource group name. Never point this lab at a production resource group."
  type        = string
  default     = "rg-azlb-probes-lab"
}

variable "lb_name" {
  description = "Name of the Standard Azure Load Balancer created in the sandbox."
  type        = string
  default     = "lb-azlb-probes-lab"
}

variable "public_ip_name" {
  description = "Name of the Standard static Public IP for the sandbox Load Balancer frontend."
  type        = string
  default     = "pip-azlb-probes-lab"
}

variable "probe_interval_seconds" {
  description = "Interval in seconds between consecutive probe attempts. Minimum is 5 seconds; ARM/CLI/API default is 15 seconds."
  type        = number
  default     = 15

  validation {
    condition     = var.probe_interval_seconds >= 5
    error_message = "probe_interval_seconds must be at least 5 seconds per official Azure Load Balancer documentation."
  }
}

variable "probe_number_of_probes" {
  description = "Number of consecutive probe failures before an instance is marked unhealthy."
  type        = number
  default     = 2

  validation {
    condition     = var.probe_number_of_probes >= 1
    error_message = "probe_number_of_probes must be at least 1."
  }
}

variable "http_request_path" {
  description = "Relative URI path queried by HTTP and HTTPS health probes (must start with /)."
  type        = string
  default     = "/healthz"

  validation {
    condition     = startswith(var.http_request_path, "/")
    error_message = "http_request_path must be a relative path starting with '/'."
  }
}

variable "tags" {
  description = "Resource tags applied to sandbox resources when enabled."
  type        = map(string)
  default = {
    environment = "sandbox-lab"
    topic       = "azure-lb-health-probes"
  }
}
