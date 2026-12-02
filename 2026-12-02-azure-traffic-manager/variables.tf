# All enable_* flags default to false so terraform apply creates ZERO billable resources
# unless the student explicitly opts in.

variable "enable_resource_group" {
  description = "Set to true to create the Azure Resource Group. Defaults to false (zero cost)."
  type        = bool
  default     = false
}

variable "enable_traffic_manager_profile" {
  description = "Set to true to create the primary Azure Traffic Manager profile. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_external_endpoints" {
  description = "Set to true to attach example external endpoints to the primary profile. Requires enable_traffic_manager_profile = true."
  type        = bool
  default     = false
}

variable "enable_nested_profile" {
  description = "Set to true to create a child Traffic Manager profile and attach it as a nested endpoint. Requires enable_traffic_manager_profile = true."
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "Name of the resource group for the Traffic Manager lab."
  type        = string
  default     = "rg-tm-lab-demo"
}

variable "resource_group_location" {
  description = "Azure region for the resource group metadata (Traffic Manager profiles themselves are global)."
  type        = string
  default     = "eastus"
}

variable "profile_name" {
  description = "Name of the primary Traffic Manager profile."
  type        = string
  default     = "tm-profile-lab-demo"
}

variable "dns_relative_name" {
  description = "Globally unique DNS prefix for <relative_name>.trafficmanager.net."
  type        = string
  default     = "tm-lab-demo-placeholder-001"
}

variable "dns_ttl" {
  description = "DNS response TTL in seconds (0 to 2147483647 per RFC 1035; Azure default is 300)."
  type        = number
  default     = 60

  validation {
    condition     = var.dns_ttl >= 0 && var.dns_ttl <= 2147483647
    error_message = "dns_ttl must be between 0 and 2147483647 seconds."
  }
}

variable "traffic_routing_method" {
  description = "Documented Traffic Manager routing method."
  type        = string
  default     = "Priority"

  validation {
    condition = contains([
      "Priority",
      "Weighted",
      "Performance",
      "Geographic",
      "MultiValue",
      "Subnet"
    ], var.traffic_routing_method)
    error_message = "traffic_routing_method must be one of Priority, Weighted, Performance, Geographic, MultiValue, or Subnet."
  }
}

variable "monitor_protocol" {
  description = "Endpoint health probe protocol: HTTP, HTTPS, or TCP."
  type        = string
  default     = "HTTPS"

  validation {
    condition     = contains(["HTTP", "HTTPS", "TCP"], var.monitor_protocol)
    error_message = "monitor_protocol must be HTTP, HTTPS, or TCP."
  }
}

variable "monitor_port" {
  description = "Endpoint health probe port."
  type        = number
  default     = 443
}

variable "monitor_path" {
  description = "Relative health probe path (required for HTTP/HTTPS; omitted for TCP)."
  type        = string
  default     = "/health"
}

variable "monitor_interval_in_seconds" {
  description = "Probing interval in seconds: 30 (normal) or 10 (fast probing)."
  type        = number
  default     = 30

  validation {
    condition     = contains([10, 30], var.monitor_interval_in_seconds)
    error_message = "monitor_interval_in_seconds must be 10 or 30."
  }
}

variable "monitor_timeout_in_seconds" {
  description = "Probe timeout in seconds (5-10 for 30s interval, 5-9 for 10s interval)."
  type        = number
  default     = 10

  validation {
    condition     = var.monitor_timeout_in_seconds >= 5 && var.monitor_timeout_in_seconds <= 10
    error_message = "monitor_timeout_in_seconds must be between 5 and 10."
  }
}

variable "monitor_tolerated_failures" {
  description = "Consecutive probe failures tolerated before marking Degraded (0 to 9; default 3)."
  type        = number
  default     = 3

  validation {
    condition     = var.monitor_tolerated_failures >= 0 && var.monitor_tolerated_failures <= 9
    error_message = "monitor_tolerated_failures must be between 0 and 9."
  }
}

variable "primary_external_target" {
  description = "Example primary external endpoint FQDN (placeholder domain)."
  type        = string
  default     = "app-primary.example.com"
}

variable "secondary_external_target" {
  description = "Example failover external endpoint FQDN (placeholder domain)."
  type        = string
  default     = "app-secondary.example.com"
}

variable "child_profile_name" {
  description = "Name of the optional nested child Traffic Manager profile."
  type        = string
  default     = "tm-child-lab-demo"
}

variable "child_dns_relative_name" {
  description = "Globally unique DNS prefix for the optional child profile."
  type        = string
  default     = "tm-child-lab-demo-placeholder-001"
}

variable "min_child_endpoints" {
  description = "Minimum healthy endpoints required in the child profile for the nested endpoint to be healthy (default 1)."
  type        = number
  default     = 1
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    lab     = "azure-traffic-manager"
    managed = "terraform"
  }
}
