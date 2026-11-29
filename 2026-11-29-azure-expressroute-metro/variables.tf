variable "resource_group_name" {
  description = "Name of the Azure resource group for the ExpressRoute Metro lab."
  type        = string
  default     = "rg-er-metro-lab-demo"
}

variable "location" {
  description = "Azure region for resource metadata (for example, westeurope near Amsterdam Metro)."
  type        = string
  default     = "westeurope"
}

variable "enable_network" {
  description = "Master safety flag. Keep false to avoid creating billable VNet gateway or public IP resources."
  type        = bool
  default     = false
}

variable "enable_metro_circuit" {
  description = "Safety flag. Keep false so a default apply creates zero billable ExpressRoute Metro circuits."
  type        = bool
  default     = false
}

variable "enable_metro_direct_port" {
  description = "Safety flag. Keep false so a default apply creates zero billable ExpressRoute Direct Metro ports."
  type        = bool
  default     = false
}

variable "metro_peering_location" {
  description = "Official ExpressRoute Metro peering location name (for example: Amsterdam Metro, Chicago Metro, Washington DC Metro)."
  type        = string
  default     = "Amsterdam Metro"
}

variable "service_provider_name" {
  description = "Supported ExpressRoute Metro service provider for the chosen peering location (for example: Megaport or Equinix)."
  type        = string
  default     = "Megaport"
}

variable "circuit_bandwidth_in_mbps" {
  description = "Bandwidth in Mbps for the partner-backed ExpressRoute Metro circuit (50, 100, 200, 500, 1000, 2000, 5000, 10000)."
  type        = number
  default     = 50
}

variable "sku_tier" {
  description = "ExpressRoute circuit SKU tier: Local, Standard, or Premium."
  type        = string
  default     = "Standard"
}

variable "sku_family" {
  description = "ExpressRoute circuit billing model: MeteredData or UnlimitedData."
  type        = string
  default     = "MeteredData"
}

variable "direct_port_peering_location" {
  description = "Official Metro ExpressRoute Direct peering location name as returned by az network express-route port location list."
  type        = string
  default     = "Amsterdam Metro"
}

variable "direct_port_bandwidth_in_gbps" {
  description = "Port pair speed in Gbps for ExpressRoute Direct (10 or 100)."
  type        = number
  default     = 10
}

variable "direct_port_encapsulation" {
  description = "Encapsulation for ExpressRoute Direct (Dot1Q or QinQ). Cannot be changed after creation."
  type        = string
  default     = "Dot1Q"
}

variable "vnet_address_space" {
  description = "Private RFC 1918 address space for the optional lab VNet."
  type        = list(string)
  default     = ["10.240.0.0/16"]
}

variable "gateway_subnet_prefix" {
  description = "Prefix for GatewaySubnet inside the optional lab VNet (/27 or larger recommended)."
  type        = string
  default     = "10.240.0.0/27"
}

variable "gateway_sku" {
  description = "Zone-redundant ExpressRoute Virtual Network Gateway SKU (ErGw1AZ, ErGw2AZ, or ErGw3AZ)."
  type        = string
  default     = "ErGw1AZ"
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    environment = "lab"
    topic       = "azure-expressroute-metro"
    managed_by  = "terraform"
  }
}
