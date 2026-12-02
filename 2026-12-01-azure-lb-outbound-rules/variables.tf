variable "location" {
  description = "Azure region for the isolated lab deployment."
  type        = string
  default     = "eastus"
}

variable "name_prefix" {
  description = "Short prefix for lab resource names."
  type        = string
  default     = "lab-alb-outbound"
}

variable "enable_lab_foundation" {
  description = "Opt-in flag to create the lab resource group, virtual network, and private subnet. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_load_balancer" {
  description = "Opt-in flag to create the Standard Public IP, Standard Load Balancer, and NIC-based backend pool. Requires enable_lab_foundation = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_public_ip_prefix" {
  description = "Opt-in flag to create an additional Standard Public IP Prefix (/31 = 2 IPs) for scaling outbound SNAT ports. Requires enable_load_balancer = true. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_inbound_rule_with_disabled_snat" {
  description = "Opt-in flag to create an example inbound load-balancing rule with disable_outbound_snat = true so an outbound rule can manage SNAT on the shared frontend IP. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_outbound_rule" {
  description = "Opt-in flag to create the Load Balancer outbound rule. Requires enable_lab_foundation = true and enable_load_balancer = true. Defaults to false."
  type        = bool
  default     = false
}

variable "outbound_protocol" {
  description = "Transport protocol for the outbound rule: All, Tcp, or Udp. ICMP is not supported by Load Balancer outbound NAT."
  type        = string
  default     = "All"

  validation {
    condition     = contains(["All", "Tcp", "Udp"], var.outbound_protocol)
    error_message = "outbound_protocol must be one of All, Tcp, or Udp."
  }
}

variable "allocated_outbound_ports" {
  description = "SNAT ports allocated per backend instance (multiple of 8, or 0 for default port allocation). Maximum per single frontend IP is 64,000."
  type        = number
  default     = 1024

  validation {
    condition     = var.allocated_outbound_ports >= 0 && var.allocated_outbound_ports <= 64000 && var.allocated_outbound_ports % 8 == 0
    error_message = "allocated_outbound_ports must be 0 or a multiple of 8 up to 64000."
  }
}

variable "idle_timeout_in_minutes" {
  description = "Outbound flow idle timeout in minutes (4 to 120; default is 4)."
  type        = number
  default     = 4

  validation {
    condition     = var.idle_timeout_in_minutes >= 4 && var.idle_timeout_in_minutes <= 120
    error_message = "idle_timeout_in_minutes must be between 4 and 120."
  }
}

variable "enable_tcp_reset" {
  description = "Send bidirectional TCP Reset (RST) packets when outbound idle timeout is reached."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to all created lab resources."
  type        = map(string)
  default = {
    environment = "lab-nonprod"
    topic       = "azure-lb-outbound-rules"
    managed_by  = "terraform"
  }
}
