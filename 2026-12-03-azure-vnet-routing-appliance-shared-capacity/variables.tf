variable "location" {
  description = "Azure region for the resource group, virtual networks, and routing appliances. Provider and all consumers must be in the same region. Confirm both standalone and shared-capacity Preview eligibility in your subscription before enabling."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure resource group created when enable_base_network is true."
  type        = string
  default     = "rg-vna-shared-capacity-lab"
}

variable "provider_vnet_name" {
  description = "Virtual network hosting the 200-Gbps shared capacity provider appliance."
  type        = string
  default     = "provider-vnet"
}

variable "consumer_vnet_name" {
  description = "Virtual network hosting the first shared capacity consumer appliance."
  type        = string
  default     = "consumer-vnet"
}

variable "extra_consumer_vnet_name" {
  description = "Virtual network hosting an optional second consumer appliance (requires quota > 2 appliances per region)."
  type        = string
  default     = "consumer2-vnet"
}

variable "provider_appliance_name" {
  description = "Name of the 200-Gbps capacity provider routing appliance."
  type        = string
  default     = "provider-vna"
}

variable "consumer_appliance_name" {
  description = "Name of the first shared capacity consumer routing appliance."
  type        = string
  default     = "consumer-vna"
}

variable "extra_consumer_appliance_name" {
  description = "Name of the optional second consumer routing appliance."
  type        = string
  default     = "consumer2-vna"
}

variable "enable_base_network" {
  description = "Safe-by-default flag. Set to true only if you want to create the resource group, virtual networks, and VirtualNetworkApplianceSubnet subnets."
  type        = bool
  default     = false
}

variable "enable_shared_capacity_pool" {
  description = "Safe-by-default flag. Set to true (with enable_base_network = true) to deploy the minimum opted-in topology: one 200-Gbps provider and one consumer (2 appliances total, within the default 2-per-region quota). WARNING: 200-Gbps routing appliances can be costly and shared capacity is Public Preview."
  type        = bool
  default     = false
}

variable "enable_extra_consumer" {
  description = "Safe-by-default flag. Set to true (with enable_shared_capacity_pool = true) to add a second consumer (3 appliances total in the region). WARNING: exceeds the default quota of 2 routing appliances per subscription per region; submit the Azure Virtual Network Routing Appliance Limit Increase Request Form first."
  type        = bool
  default     = false
}

variable "enable_sample_udrs" {
  description = "Safe-by-default flag. Set to true (with enable_shared_capacity_pool = true) to create example spoke route tables demonstrating that each VNet routes to its own appliance private IP (never detouring through the provider)."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    lab     = "azure-vnet-routing-appliance-shared-capacity"
    preview = "shared-capacity-pool"
  }
}
