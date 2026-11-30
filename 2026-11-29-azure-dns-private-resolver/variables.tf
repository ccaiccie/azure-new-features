variable "enable_network" {
  description = "Set to true to create the resource group, hub VNet, delegated /28 subnets, and inbound NSG. Defaults to false for a zero-cost dry run."
  type        = bool
  default     = false
}

variable "enable_dns_resolver" {
  description = "Set to true (along with enable_network) to create the billable Azure DNS Private Resolver, inbound endpoint, outbound endpoint, and forwarding ruleset. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_private_dns_zone" {
  description = "Set to true (along with enable_network) to create a sample Azure Private DNS zone linked to the hub VNet. Defaults to false."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for all resources (must support Azure DNS Private Resolver)."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group for the lab."
  type        = string
  default     = "rg-dns-resolver-lab"
}

variable "hub_vnet_name" {
  description = "Name of the hub virtual network."
  type        = string
  default     = "vnet-hub-dns-lab"
}

variable "hub_vnet_cidr" {
  description = "Address space for the hub VNet."
  type        = string
  default     = "10.10.0.0/16"
}

variable "inbound_subnet_cidr" {
  description = "Dedicated /28 to /24 subnet CIDR for the inbound endpoint (delegated to Microsoft.Network/dnsResolvers)."
  type        = string
  default     = "10.10.1.0/28"
}

variable "outbound_subnet_cidr" {
  description = "Dedicated /28 to /24 subnet CIDR for the outbound endpoint (delegated to Microsoft.Network/dnsResolvers)."
  type        = string
  default     = "10.10.2.0/28"
}

variable "allowed_dns_source_cidrs" {
  description = "Trusted on-premises or peered VNet CIDRs allowed to query the inbound endpoint on UDP/TCP 53."
  type        = list(string)
  default     = ["10.100.0.0/16"]
}

variable "private_dns_zone_name" {
  description = "Sample Azure Private DNS zone linked to the hub VNet."
  type        = string
  default     = "azure.contoso.internal"
}

variable "onprem_forward_domain" {
  description = "On-premises DNS domain suffix to forward via the outbound endpoint (must end with a trailing dot)."
  type        = string
  default     = "corp.contoso.local."
}

variable "onprem_dns_servers" {
  description = "One to six on-premises target DNS servers for the forwarding rule."
  type = list(object({
    ip_address = string
    port       = optional(number, 53)
  }))
  default = [
    {
      ip_address = "10.100.0.2"
      port       = 53
    }
  ]

  validation {
    condition     = length(var.onprem_dns_servers) >= 1 && length(var.onprem_dns_servers) <= 6
    error_message = "Azure DNS Private Resolver supports between 1 and 6 target DNS servers per forwarding rule."
  }
}

variable "tags" {
  description = "Common tags applied to created resources."
  type        = map(string)
  default = {
    environment = "lab"
    topic       = "azure-dns-private-resolver"
    managed_by  = "terraform"
  }
}
