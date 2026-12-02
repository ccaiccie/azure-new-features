variable "enable_resource_group" {
  description = "Opt-in flag to create the lab resource group. Defaults to false so terraform apply creates zero billable resources."
  type        = bool
  default     = false
}

variable "enable_network" {
  description = "Opt-in flag to create the lab VNet, dedicated Application Gateway subnet, NSG, and Standard static public IP. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_application_gateway" {
  description = "Opt-in flag to create the billable Standard_v2 Application Gateway with a custom health probe. Requires enable_resource_group = true and enable_network = true."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for optional opt-in lab deployment."
  type        = string
  default     = "eastus2"
}

variable "prefix" {
  description = "Naming prefix for isolated lab resources."
  type        = string
  default     = "appgw-probe-lab"
}

variable "vnet_address_space" {
  description = "Private address space for the isolated lab VNet."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "appgw_subnet_prefix" {
  description = "Dedicated subnet prefix for Application Gateway (must contain no other resource types)."
  type        = string
  default     = "10.20.1.0/24"
}

variable "backend_ip_addresses" {
  description = "Example RFC 5737 documentation IP addresses for the backend pool. Replace with your own lab backend IPs if deploying."
  type        = list(string)
  default     = ["192.0.2.10", "192.0.2.11"]
}

variable "probe_protocol" {
  description = "Custom probe protocol (Http or Https). Must match the protocol of the associated backend HTTP settings."
  type        = string
  default     = "Http"

  validation {
    condition     = contains(["Http", "Https"], var.probe_protocol)
    error_message = "probe_protocol must be Http or Https."
  }
}

variable "probe_host" {
  description = "Host header (and SNI in v2 SKU) sent by the custom health probe when pick_host_name_from_backend_http_settings is false."
  type        = string
  default     = "app-health.contoso.example"
}

variable "probe_path" {
  description = "Relative URL path for the custom health probe. Must start with '/'."
  type        = string
  default     = "/healthz"

  validation {
    condition     = startswith(var.probe_path, "/")
    error_message = "probe_path must start with '/'."
  }
}

variable "probe_port" {
  description = "Optional custom destination port for the probe (1-65535, v2 SKU only). Set to null to inherit the port from backend HTTP settings."
  type        = number
  default     = 8080
}

variable "probe_interval_seconds" {
  description = "Time interval in seconds between consecutive health probes (1-86400)."
  type        = number
  default     = 30
}

variable "probe_timeout_seconds" {
  description = "Timeout in seconds before a single probe request is marked as failed (1-86400)."
  type        = number
  default     = 30
}

variable "probe_unhealthy_threshold" {
  description = "Consecutive failed probes required before marking a backend server unhealthy (1-20)."
  type        = number
  default     = 3
}

variable "probe_min_servers" {
  description = "Minimum number of backend servers always marked healthy. Keep at 0 unless you understand the risk of routing traffic to failing servers."
  type        = number
  default     = 0
}

variable "probe_match_status_codes" {
  description = "Healthy HTTP status codes or ranges accepted by the custom probe."
  type        = list(string)
  default     = ["200-399"]
}

variable "probe_match_body" {
  description = "Optional plain-text substring (not regex, max 4090 chars) that must appear in the HTTP response body. Leave empty to skip body matching."
  type        = string
  default     = ""
}

variable "backend_port" {
  description = "Backend listener port configured in backend HTTP settings."
  type        = number
  default     = 80
}

variable "connection_draining_timeout_seconds" {
  description = "Connection draining timeout in seconds (1-3600) for graceful backend removal."
  type        = number
  default     = 60
}
