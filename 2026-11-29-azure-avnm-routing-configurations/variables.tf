# ==============================================================================
# Safe-by-default feature flags
# Every flag defaults to false so `terraform apply` creates ZERO billable VNets,
# network managers, routing configurations, deployments, or route tables unless
# you explicitly opt in.
# ==============================================================================

variable "enable_network" {
  type        = bool
  default     = false
  description = "Create the resource group and two sample spoke virtual networks (vnet-001 and vnet-002)."
}

variable "enable_network_manager" {
  type        = bool
  default     = false
  description = "Create the Azure Virtual Network Manager instance (scope_accesses = [\"Routing\"]) and network group with static members."
}

variable "enable_routing_configuration" {
  type        = bool
  default     = false
  description = "Create the AVNM routing configuration, rule collection, and route rule (not deployed until enable_deploy = true)."
}

variable "enable_deploy" {
  type        = bool
  default     = false
  description = "Deploy/commit the Routing configuration to the target region. WARNING: deploying creates or updates route tables in the target network group."
}

# ==============================================================================
# Naming and region settings
# ==============================================================================

variable "location" {
  type        = string
  default     = "westus2"
  description = "Azure region for the lab resources and routing deployment target location."
}

variable "resource_group_name" {
  type        = string
  default     = "rg-avnm-routing-lab"
  description = "Name of the resource group for the lab."
}

variable "network_manager_name" {
  type        = string
  default     = "avnm-routing-lab"
  description = "Name of the Azure Virtual Network Manager instance."
}

variable "network_group_name" {
  type        = string
  default     = "ng-spokes-routing"
  description = "Name of the target network group."
}

variable "routing_configuration_name" {
  type        = string
  default     = "rc-central-udr"
  description = "Name of the AVNM routing configuration."
}

variable "route_table_usage_mode" {
  type        = string
  default     = "ManagedOnly"
  description = "Route table usage mode: ManagedOnly (default) or UseExisting (requires Azure Network API version 2025-01-01 or later)."

  validation {
    condition     = contains(["ManagedOnly", "UseExisting"], var.route_table_usage_mode)
    error_message = "route_table_usage_mode must be either ManagedOnly or UseExisting."
  }
}

variable "rule_collection_name" {
  type        = string
  default     = "rc-col-spokes"
  description = "Name of the routing rule collection."
}

variable "bgp_route_propagation_enabled" {
  type        = bool
  default     = false
  description = "Whether BGP route propagation is enabled on the routing rule collection (defaults to false)."
}

variable "routing_rule_name" {
  type        = string
  default     = "rr-default-to-nva"
  description = "Name of the routing rule inside the rule collection."
}

variable "destination_type" {
  type        = string
  default     = "AddressPrefix"
  description = "Destination type for the routing rule: AddressPrefix or ServiceTag."

  validation {
    condition     = contains(["AddressPrefix", "ServiceTag"], var.destination_type)
    error_message = "destination_type must be either AddressPrefix or ServiceTag."
  }
}

variable "destination_address" {
  type        = string
  default     = "0.0.0.0/0"
  description = "Destination CIDR prefix (e.g., 0.0.0.0/0) or ServiceTag name."
}

variable "next_hop_type" {
  type        = string
  default     = "VirtualAppliance"
  description = "Official AVNM routing rule next hop type: Internet, NoNextHop, VirtualAppliance, VirtualNetworkGateway, or VnetLocal."

  validation {
    condition     = contains(["Internet", "NoNextHop", "VirtualAppliance", "VirtualNetworkGateway", "VnetLocal"], var.next_hop_type)
    error_message = "next_hop_type must be one of Internet, NoNextHop, VirtualAppliance, VirtualNetworkGateway, or VnetLocal."
  }
}

variable "next_hop_address" {
  type        = string
  default     = "10.0.1.4"
  description = "Next hop private IP address (required only when next_hop_type is VirtualAppliance)."
}

variable "tags" {
  type = map(string)
  default = {
    environment = "lab"
    topic       = "avnm-routing-configurations"
    managed_by  = "terraform"
  }
  description = "Common tags applied to supported resources."
}
