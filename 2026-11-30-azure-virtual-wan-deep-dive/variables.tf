variable "enable_virtual_wan" {
  description = "Master safety flag. Keep false for zero-cost dry runs. Set true only when you intend to deploy Azure Virtual WAN resources."
  type        = bool
  default     = false
}

variable "enable_hub" {
  description = "Billable resource flag. Virtual hubs bill continuously per deployment hour once created, even with no gateways attached. Keep false by default."
  type        = bool
  default     = false
}

variable "enable_spoke_connection" {
  description = "Creates a sample spoke VNet and connects it to the virtual hub. Requires enable_virtual_wan = true and enable_hub = true."
  type        = bool
  default     = false
}

variable "enable_custom_route_table" {
  description = "Creates a custom virtual hub route table with a label and associates the spoke connection with it. Cannot be combined with enable_routing_intent = true on the same hub."
  type        = bool
  default     = false
}

variable "enable_routing_intent" {
  description = "Creates azurerm_virtual_hub_routing_intent pointing Internet and PrivateTraffic to routing_intent_next_hop_id. Requires enable_custom_route_table = false and a valid hub firewall/NVA resource ID."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the Virtual WAN, virtual hub, and sample spoke VNet."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Resource group name created when enable_virtual_wan = true."
  type        = string
  default     = "rg-vwan-lab-eastus"
}

variable "virtual_wan_name" {
  description = "Name of the Azure Virtual WAN resource."
  type        = string
  default     = "vwan-lab-global"
}

variable "virtual_wan_type" {
  description = "Virtual WAN SKU type: Basic (S2S VPN only) or Standard (ExpressRoute, P2S, S2S, inter-hub transit, VNet-to-VNet, Firewall/NVA). Cannot downgrade Standard to Basic."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard"], var.virtual_wan_type)
    error_message = "virtual_wan_type must be either \"Basic\" or \"Standard\"."
  }
}

variable "virtual_hub_name" {
  description = "Name of the virtual hub."
  type        = string
  default     = "vhub-lab-eastus"
}

variable "virtual_hub_address_prefix" {
  description = "Non-overlapping CIDR for the virtual hub. Minimum /24, recommended /23, and minimum /22 if deploying Azure Firewall into the hub. Cannot be changed after creation."
  type        = string
  default     = "10.200.0.0/23"
}

variable "hub_routing_preference" {
  description = "Virtual hub routing preference for on-premises routes: ExpressRoute (default), VpnGateway, or ASPath."
  type        = string
  default     = "ExpressRoute"

  validation {
    condition     = contains(["ExpressRoute", "VpnGateway", "ASPath"], var.hub_routing_preference)
    error_message = "hub_routing_preference must be \"ExpressRoute\", \"VpnGateway\", or \"ASPath\"."
  }
}

variable "spoke_vnet_name" {
  description = "Name of the sample spoke virtual network."
  type        = string
  default     = "vnet-spoke-app-eastus"
}

variable "spoke_vnet_address_space" {
  description = "Address space for the sample spoke virtual network. Must not overlap with the virtual hub address prefix."
  type        = list(string)
  default     = ["10.201.0.0/16"]
}

variable "spoke_subnet_address_prefix" {
  description = "Workload subnet prefix inside the sample spoke virtual network."
  type        = string
  default     = "10.201.1.0/24"
}

variable "routing_intent_next_hop_id" {
  description = "Resource ID of an Azure Firewall (AZFW_Hub) or eligible hub NVA/SaaS next hop. Required only when enable_routing_intent = true."
  type        = string
  default     = null
}

variable "tags" {
  description = "Common tags applied to created Azure resources."
  type        = map(string)
  default = {
    environment = "lab"
    lesson      = "azure-virtual-wan-deep-dive"
    managed_by  = "terraform"
  }
}
