variable "enable_load_balancer" {
  description = "Master safety switch. Keep false by default so terraform apply creates zero billable Azure Load Balancer or related resources."
  type        = bool
  default     = false
}

variable "enable_ha_ports" {
  description = "Create the HA Ports load-balancing rule (protocol All, frontend_port 0, backend_port 0). Requires enable_load_balancer = true."
  type        = bool
  default     = false
}

variable "enable_floating_ip" {
  description = "Enable Floating IP (Direct Server Return) on the HA Ports rule. Required for backend port reuse or multiple HA Ports rules targeting the same backend pool."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the lab resources."
  type        = string
  default     = "eastus"
}

variable "prefix" {
  description = "Short naming prefix for lab resources."
  type        = string
  default     = "nt-haports"
}

variable "vnet_address_space" {
  description = "Address space for the lab virtual network."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "nva_subnet_prefix" {
  description = "Subnet prefix for the internal Standard Load Balancer frontend and NVA backend pool."
  type        = string
  default     = "10.20.1.0/24"
}

variable "lb_private_ip_address" {
  description = "Static private IP address for the internal Standard Load Balancer frontend."
  type        = string
  default     = "10.20.1.10"
}

variable "probe_protocol" {
  description = "Health probe protocol (Tcp, Http, or Https)."
  type        = string
  default     = "Tcp"

  validation {
    condition     = contains(["Tcp", "Http", "Https"], var.probe_protocol)
    error_message = "probe_protocol must be Tcp, Http, or Https."
  }
}

variable "probe_port" {
  description = "Health probe port monitored on the backend NVA instances."
  type        = number
  default     = 8080
}

variable "probe_request_path" {
  description = "Request path when probe_protocol is Http or Https. Ignored for Tcp."
  type        = string
  default     = "/healthz"
}

variable "idle_timeout_in_minutes" {
  description = "TCP idle timeout in minutes (4 to 30). Note: TCP idle timeout is not supported for ILB HA ports when a UDR forwards traffic to the internal load balancer."
  type        = number
  default     = 4

  validation {
    condition     = var.idle_timeout_in_minutes >= 4 && var.idle_timeout_in_minutes <= 30
    error_message = "idle_timeout_in_minutes must be between 4 and 30."
  }
}

variable "enable_tcp_reset" {
  description = "Enable bidirectional TCP Reset on idle timeout. Note: TCP reset is not supported for ILB HA ports with NVA/UDR forwarding paths."
  type        = bool
  default     = false
}
