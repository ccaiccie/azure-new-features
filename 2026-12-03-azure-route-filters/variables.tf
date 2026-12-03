variable "enable_resource_group" {
  description = "Safety toggle. Must stay false by default so terraform apply creates zero resources unless you explicitly opt in."
  type        = bool
  default     = false
}

variable "enable_route_filter" {
  description = "Safety toggle to create the Azure Route Filter resource (requires enable_resource_group = true). Does NOT create an ExpressRoute circuit."
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "Name of the resource group for the route filter."
  type        = string
  default     = "rg-er-routefilter-lab"
}

variable "location" {
  description = "Azure region for the route filter. Per official docs, the route filter location must match the ExpressRoute circuit location."
  type        = string
  default     = "eastus"
}

variable "route_filter_name" {
  description = "Name of the ExpressRoute route filter."
  type        = string
  default     = "rf-mspeering-lab"
}

variable "rule_name" {
  description = "Name of the single Allow rule inside the route filter (per official docs, a route filter can have only one rule, of type Allow)."
  type        = string
  default     = "Allow-Selected-Communities"
}

variable "bgp_communities" {
  description = "List of BGP community values to allow. Consult the official ExpressRoute routing requirements page or run 'az network route-filter rule list-service-communities' for current values. Microsoft 365 communities require Microsoft authorization."
  type        = list(string)
  default     = ["12076:51004"]
}

variable "existing_circuit_name" {
  description = "Placeholder name of an existing provisioned ExpressRoute circuit used only in the printed CLI attach command output. This lab never creates a circuit."
  type        = string
  default     = "er-circuit-existing-example"
}

variable "tags" {
  description = "Optional resource tags."
  type        = map(string)
  default = {
    lab     = "azure-expressroute-route-filters"
    managed = "terraform"
  }
}
