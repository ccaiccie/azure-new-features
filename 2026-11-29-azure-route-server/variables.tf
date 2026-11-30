variable "enable_network" {
  description = "Safety switch: set true to create the Resource Group, Hub VNet, and subnets. Defaults to false so a default apply creates zero resources."
  type        = bool
  default     = false
}

variable "enable_route_server" {
  description = "Safety switch: set true (with enable_network = true) to deploy the billable Standard Public IP and Azure Route Server. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_bgp_connection" {
  description = "Set true (with enable_route_server = true) to create the example BGP peer connection to an NVA."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the hub VNet and Azure Route Server."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Azure Resource Group."
  type        = string
  default     = "rg-routeserver-lab"
}

variable "vnet_name" {
  description = "Name of the hub Virtual Network."
  type        = string
  default     = "vnet-hub-rs"
}

variable "vnet_address_space" {
  description = "Address space for the hub Virtual Network."
  type        = list(string)
  default     = ["10.10.0.0/16"]
}

variable "route_server_subnet_prefix" {
  description = "CIDR for the dedicated RouteServerSubnet. Current Microsoft Learn docs require /26 or larger."
  type        = string
  default     = "10.10.1.0/26"
}

variable "nva_subnet_prefix" {
  description = "CIDR for the NVA subnet inside the hub VNet."
  type        = string
  default     = "10.10.0.0/24"
}

variable "route_server_name" {
  description = "Name of the Azure Route Server resource."
  type        = string
  default     = "ars-hub-lab"
}

variable "public_ip_name" {
  description = "Name of the required Standard Static Public IP for Azure Route Server management."
  type        = string
  default     = "pip-ars-hub-lab"
}

variable "branch_to_branch_traffic_enabled" {
  description = "Enable route exchange between NVAs and ExpressRoute/VPN gateways in the same VNet. Defaults to false."
  type        = bool
  default     = false
}

variable "hub_routing_preference" {
  description = "Route selection preference when the same prefix is learned from multiple sources: ExpressRoute, VpnGateway, or ASPath."
  type        = string
  default     = "ExpressRoute"

  validation {
    condition     = contains(["ExpressRoute", "VpnGateway", "ASPath"], var.hub_routing_preference)
    error_message = "hub_routing_preference must be one of: ExpressRoute, VpnGateway, ASPath."
  }
}

variable "nva_peer_name" {
  description = "Identifier for the BGP peering session on Azure Route Server."
  type        = string
  default     = "peer-nva-hub-01"
}

variable "nva_peer_asn" {
  description = "16-bit ASN of the NVA (must not be Azure-reserved such as 65515, 65517-65520, 8074, 8075, 12076, or IANA-reserved)."
  type        = number
  default     = 65001

  validation {
    condition = (
      var.nva_peer_asn >= 1 &&
      var.nva_peer_asn <= 65534 &&
      !contains([8074, 8075, 12076, 23456, 65515, 65517, 65518, 65519, 65520], var.nva_peer_asn) &&
      !(var.nva_peer_asn >= 64496 && var.nva_peer_asn <= 64511)
    )
    error_message = "Azure Route Server supports 16-bit ASNs only and disallows Azure-reserved (8074, 8075, 12076, 65515, 65517-65520) and IANA-reserved ASNs."
  }
}

variable "nva_peer_ip" {
  description = "Private IPv4 address of the NVA inside the hub (or peered) VNet."
  type        = string
  default     = "10.10.0.4"
}

variable "tags" {
  description = "Tags applied to all created resources."
  type        = map(string)
  default = {
    environment = "lab"
    lesson      = "2026-11-29-azure-route-server"
    managed_by  = "terraform"
  }
}
