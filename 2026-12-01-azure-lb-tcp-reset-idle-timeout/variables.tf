variable "enable_lab_network" {
  description = "Set to true to deploy the isolated lab resource group, VNet, subnet, and Standard Public IP. Defaults to false so apply creates zero billable resources."
  type        = bool
  default     = false
}

variable "enable_standard_lb" {
  description = "Set to true (with enable_lab_network = true) to deploy the Standard Azure Load Balancer and backend pool. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_lb_rule_tcp_reset" {
  description = "Set to true (with enable_standard_lb = true) to deploy the TCP load-balancing rule with configurable idle timeout and TCP reset. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_inbound_nat_rule_tcp_reset" {
  description = "Set to true (with enable_standard_lb = true) to deploy an inbound NAT rule demonstrating idle timeout and TCP reset. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_outbound_rule_tcp_reset" {
  description = "Set to true (with enable_standard_lb = true) to deploy an outbound rule demonstrating idle timeout (4-120 min) and TCP reset. Defaults to false."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the isolated lab resources (only used if enable_* flags are set to true)."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the isolated non-production resource group."
  type        = string
  default     = "rg-lab-alb-tcpreset-demo"
}

variable "name_prefix" {
  description = "Short prefix for lab resource names."
  type        = string
  default     = "lab-alb-tcprst"
}

variable "lb_rule_idle_timeout_minutes" {
  description = "Idle timeout in minutes for the load-balancing rule (official Standard LB range: 4 to 100 minutes; default 4)."
  type        = number
  default     = 15

  validation {
    condition     = var.lb_rule_idle_timeout_minutes >= 4 && var.lb_rule_idle_timeout_minutes <= 100
    error_message = "Per official Microsoft Learn docs, Standard Load Balancer load-balancing rules support an idle timeout from 4 to 100 minutes."
  }
}

variable "lb_rule_enable_tcp_reset" {
  description = "Enable bidirectional TCP reset on idle timeout for the load-balancing rule."
  type        = bool
  default     = true
}

variable "nat_rule_idle_timeout_minutes" {
  description = "Idle timeout in minutes for the inbound NAT rule (official Standard LB range: 4 to 100 minutes; default 4)."
  type        = number
  default     = 10

  validation {
    condition     = var.nat_rule_idle_timeout_minutes >= 4 && var.nat_rule_idle_timeout_minutes <= 100
    error_message = "Per official Microsoft Learn docs, Standard Load Balancer inbound NAT rules support an idle timeout from 4 to 100 minutes."
  }
}

variable "nat_rule_enable_tcp_reset" {
  description = "Enable bidirectional TCP reset on idle timeout for the inbound NAT rule."
  type        = bool
  default     = true
}

variable "outbound_rule_idle_timeout_minutes" {
  description = "Idle timeout in minutes for the outbound rule (official Standard LB range: 4 to 120 minutes; default 4)."
  type        = number
  default     = 20

  validation {
    condition     = var.outbound_rule_idle_timeout_minutes >= 4 && var.outbound_rule_idle_timeout_minutes <= 120
    error_message = "Per official Microsoft Learn docs, Standard Load Balancer outbound rules support an idle timeout from 4 to 120 minutes."
  }
}

variable "outbound_rule_enable_tcp_reset" {
  description = "Enable bidirectional TCP reset on idle timeout for the outbound rule."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to lab resources when opted in."
  type        = map(string)
  default = {
    environment = "lab-nonprod"
    topic       = "azure-lb-tcp-reset-idle-timeout"
    managed_by  = "terraform"
  }
}
