variable "project_prefix" {
  description = "Prefix used for naming lab resources."
  type        = string
  default     = "nt-crlb-lab"
}

variable "home_region" {
  description = "Official Azure home region for the Global-tier Public IP and Global Load Balancer (e.g., eastus2, centralus, westus, northeurope, westeurope, uksouth, eastasia, southeastasia)."
  type        = string
  default     = "eastus2"

  validation {
    condition = contains([
      "centralus",
      "eastasia",
      "eastus2",
      "northeurope",
      "southeastasia",
      "uksouth",
      "usgovvirginia",
      "westeurope",
      "westus",
      "chinanorth2"
    ], lower(var.home_region))
    error_message = "home_region must be one of the official Azure Cross-region Load Balancer home regions."
  }
}

variable "region_1" {
  description = "Primary regional Standard Load Balancer region (can be any publicly available Azure region)."
  type        = string
  default     = "eastus"
}

variable "region_2" {
  description = "Secondary regional Standard Load Balancer region (can be any publicly available Azure region)."
  type        = string
  default     = "westus2"
}

variable "enable_regional_load_balancer" {
  description = "Safe-by-default switch. Set to true to deploy two regional Standard Load Balancers and regional Standard static Public IPs (billable)."
  type        = bool
  default     = false
}

variable "enable_global_load_balancer" {
  description = "Safe-by-default switch. Set to true (together with enable_regional_load_balancer = true) to deploy the Global-tier Public IP and Cross-region Load Balancer (billable)."
  type        = bool
  default     = false
}

variable "frontend_port" {
  description = "Frontend TCP port on the Global Load Balancer and matching frontend port on each regional Standard Load Balancer."
  type        = number
  default     = 80
}

variable "backend_port" {
  description = "Backend TCP port on the regional Standard Load Balancer rule (where regional VMs listen)."
  type        = number
  default     = 80
}

variable "enable_floating_ip" {
  description = "Enable Floating IP (Direct Server Return) on the Global Load Balancer rule. Requires loopback interface configuration on backend VMs."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    lab     = "azure-cross-region-load-balancer"
    owner   = "network-technician"
    cleanup = "delete-after-lab"
  }
}
