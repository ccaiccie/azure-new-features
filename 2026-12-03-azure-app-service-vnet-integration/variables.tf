variable "location" {
  description = "Azure region for the virtual network, App Service plan, and optional NAT Gateway (must match for regional VNet integration)."
  type        = string
  default     = "westus2"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group for the lab."
  type        = string
  default     = "rg-appservice-vnet-lab"
}

variable "vnet_name" {
  description = "Name of the Azure virtual network."
  type        = string
  default     = "vnet-appservice-lab"
}

variable "vnet_address_space" {
  description = "VNet CIDR block chosen to avoid documented Windows App Service worker infrastructure ranges."
  type        = list(string)
  default     = ["10.220.0.0/16"]
}

variable "integration_subnet_prefix" {
  description = "Dedicated /26 subnet for App Service regional VNet integration (64 IPs; 5 reserved by Azure)."
  type        = string
  default     = "10.220.1.0/26"
}

variable "workload_subnet_prefix" {
  description = "Example destination subnet in the same VNet for private resources."
  type        = string
  default     = "10.220.2.0/24"
}

variable "app_service_plan_sku" {
  description = "Supported dedicated compute SKU for regional VNet integration (e.g., B1, S1, P0v3, P1v3, P0v4)."
  type        = string
  default     = "B1"
}

variable "app_name" {
  description = "Globally unique Linux Web App name when enable_app_service is set to true."
  type        = string
  default     = "app-vnet-integration-lab-example"
}

variable "route_all_traffic" {
  description = "When true, sets vnet_route_all_enabled on the web app so all outbound application traffic routes through the VNet."
  type        = bool
  default     = true
}

# Safe-by-default feature flags: all default to false so terraform apply creates zero billable resources.
variable "enable_network" {
  description = "Opt-in flag to create the resource group, virtual network, delegated integration subnet, and NSG."
  type        = bool
  default     = false
}

variable "enable_app_service" {
  description = "Opt-in flag to create the App Service plan and Linux Web App with regional VNet integration (requires enable_network = true)."
  type        = bool
  default     = false
}

variable "enable_nat_gateway" {
  description = "Opt-in flag to create a Standard Public IP and Azure NAT Gateway attached to the integration subnet (requires enable_network = true)."
  type        = bool
  default     = false
}
