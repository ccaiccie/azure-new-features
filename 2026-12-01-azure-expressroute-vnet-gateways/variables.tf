variable "enable_resource_group" {
  description = "Opt-in flag to create the lab resource group. Defaults to false so terraform apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_vnet_and_gateway_subnet" {
  description = "Opt-in flag to create the lab virtual network and GatewaySubnet. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_public_ip" {
  description = "Opt-in flag to create a Standard Static Public IP for the ExpressRoute gateway. Billable when enabled. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_expressroute_gateway" {
  description = "Opt-in flag to create the ExpressRoute virtual network gateway. Billable and can take 45 minutes or more to deploy. Requires all upstream enable_* flags = true."
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "Name of the isolated lab resource group (never point this at a production resource group)."
  type        = string
  default     = "rg-er-gw-lab"
}

variable "location" {
  description = "Azure region for the lab resources (must support Availability Zones when using AZ-enabled SKUs)."
  type        = string
  default     = "eastus"
}

variable "vnet_name" {
  description = "Name of the isolated lab virtual network."
  type        = string
  default     = "vnet-er-gw-lab"
}

variable "vnet_address_space" {
  description = "Address space for the lab virtual network."
  type        = list(string)
  default     = ["10.240.0.0/16"]
}

variable "gateway_subnet_prefixes" {
  description = "Address prefix(es) for GatewaySubnet. Official docs require /27 or larger (/26 or larger for 16 circuits; add an IPv6 /64 or larger for dual-stack)."
  type        = list(string)
  default     = ["10.240.255.0/26"]
}

variable "workload_subnet_prefix" {
  description = "Address prefix for a sample non-gateway workload subnet."
  type        = string
  default     = "10.240.1.0/24"
}

variable "public_ip_name" {
  description = "Name of the Standard Static Public IP address used by the gateway IP configuration."
  type        = string
  default     = "pip-er-gw-lab"
}

variable "public_ip_zones" {
  description = "Availability Zones for the Standard Public IP. Use [\"1\", \"2\", \"3\"] for zone-redundant deployment, or a single zone such as [\"1\"] for zonal deployment where supported."
  type        = list(string)
  default     = ["1", "2", "3"]
}

variable "gateway_name" {
  description = "Name of the ExpressRoute virtual network gateway resource."
  type        = string
  default     = "ergw-lab-01"
}

variable "gateway_sku" {
  description = "Official ExpressRoute virtual network gateway SKU: Standard, HighPerformance, UltraPerformance, ErGw1AZ, ErGw2AZ, ErGw3AZ, or ErGwScale."
  type        = string
  default     = "ErGw1AZ"

  validation {
    condition = contains([
      "Standard",
      "HighPerformance",
      "UltraPerformance",
      "ErGw1AZ",
      "ErGw2AZ",
      "ErGw3AZ",
      "ErGwScale"
    ], var.gateway_sku)
    error_message = "gateway_sku must be an official ExpressRoute gateway SKU (Standard, HighPerformance, UltraPerformance, ErGw1AZ, ErGw2AZ, ErGw3AZ, or ErGwScale)."
  }
}

variable "remote_vnet_traffic_enabled" {
  description = "Allow VNet-to-VNet traffic through an ExpressRoute circuit. Official docs note this is disabled by default and VNet peering is recommended instead."
  type        = bool
  default     = false
}

variable "virtual_wan_traffic_enabled" {
  description = "Allow VNet-to-Virtual WAN traffic through a shared ExpressRoute circuit. Disabled by default per official docs."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to lab resources when opted in."
  type        = map(string)
  default = {
    environment = "lab-isolated"
    purpose     = "expressroute-vnet-gateway-demo"
    managed_by  = "terraform"
  }
}
