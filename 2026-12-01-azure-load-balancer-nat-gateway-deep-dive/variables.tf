variable "resource_group_name" {
  description = "Name of the Azure Resource Group for the lab."
  type        = string
  default     = "rg-az-lb-nat-lab"
}

variable "location" {
  description = "Azure region supporting Availability Zones."
  type        = string
  default     = "eastus"
}

variable "vnet_address_space" {
  description = "CIDR address space for the lab Virtual Network."
  type        = list(string)
  default     = ["10.40.0.0/16"]
}

variable "nva_subnet_prefix" {
  description = "Subnet CIDR reserved for the internal Standard Load Balancer frontend and NVA backend pool."
  type        = string
  default     = "10.40.1.0/24"
}

variable "workload_subnet_prefix" {
  description = "Private workload subnet CIDR associated with the optional NAT Gateway."
  type        = string
  default     = "10.40.2.0/24"
}

variable "enable_load_balancer" {
  description = "Opt-in flag to create the billable Internal Standard Load Balancer with an HA Ports rule. Defaults to false for zero cost."
  type        = bool
  default     = false
}

variable "lb_private_ip_address" {
  description = "Static private IP address for the internal Standard Load Balancer frontend inside the NVA subnet."
  type        = string
  default     = "10.40.1.10"
}

variable "lb_probe_port" {
  description = "TCP health probe port checked against backend NVA instances."
  type        = number
  default     = 8080

  validation {
    condition     = var.lb_probe_port >= 1 && var.lb_probe_port <= 65535
    error_message = "lb_probe_port must be between 1 and 65535."
  }
}

variable "enable_nat_gateway" {
  description = "Opt-in flag to create the billable Azure NAT Gateway and Public IP Prefix. Defaults to false for zero cost."
  type        = bool
  default     = false
}

variable "nat_gateway_sku_name" {
  description = "Azure NAT Gateway SKU: Standard (zonal) or StandardV2 (zone-redundant)."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Standard", "StandardV2"], var.nat_gateway_sku_name)
    error_message = "nat_gateway_sku_name must be Standard or StandardV2."
  }
}

variable "nat_gateway_zone" {
  description = "Single availability zone used when nat_gateway_sku_name is Standard. Ignored for StandardV2."
  type        = string
  default     = "1"

  validation {
    condition     = contains(["1", "2", "3"], var.nat_gateway_zone)
    error_message = "nat_gateway_zone must be 1, 2, or 3."
  }
}

variable "nat_gateway_idle_timeout_minutes" {
  description = "TCP idle timeout in minutes for NAT Gateway flows (4 to 120; Microsoft recommends keeping the default 4 minutes)."
  type        = number
  default     = 4

  validation {
    condition     = var.nat_gateway_idle_timeout_minutes >= 4 && var.nat_gateway_idle_timeout_minutes <= 120
    error_message = "nat_gateway_idle_timeout_minutes must be between 4 and 120."
  }
}

variable "public_ip_prefix_length" {
  description = "IPv4 prefix length for the NAT Gateway Public IP Prefix (28 = 16 IPs max, 29 = 8 IPs, 30 = 4 IPs, 31 = 2 IPs)."
  type        = number
  default     = 30

  validation {
    condition     = var.public_ip_prefix_length >= 28 && var.public_ip_prefix_length <= 31
    error_message = "public_ip_prefix_length must be between 28 and 31 for IPv4 NAT Gateway."
  }
}

variable "tags" {
  description = "Common tags applied to lab resources."
  type        = map(string)
  default = {
    project     = "azure-lb-nat-gateway-deep-dive"
    environment = "lab"
    managed_by  = "terraform"
  }
}
