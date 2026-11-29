variable "create_resolver" {
  description = "Explicit opt-in gate. Azure DNS Private Resolver inbound and outbound endpoints bill until deleted (~$180/month each, plus ~$2.50/month per ruleset, prorated hourly in US East). Defaults to false so no billable resources are created unless you opt in."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the hub VNet, spoke VNet, and Private DNS Resolver (must be a supported region; all resolver resources and linked VNets must share the same region)."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group created for this lab."
  type        = string
  default     = "rg-dns-resolver-lab"
}

variable "hub_vnet_address_space" {
  description = "IPv4 CIDR block for the hub virtual network."
  type        = string
  default     = "10.10.0.0/16"
}

variable "inbound_subnet_prefix" {
  description = "Dedicated /28 to /24 subnet prefix for the inbound endpoint (delegated only to Microsoft.Network/dnsResolvers)."
  type        = string
  default     = "10.10.0.0/28"
}

variable "outbound_subnet_prefix" {
  description = "Separate dedicated /28 to /24 subnet prefix for the outbound endpoint (delegated only to Microsoft.Network/dnsResolvers)."
  type        = string
  default     = "10.10.0.16/28"
}

variable "spoke_vnet_address_space" {
  description = "IPv4 CIDR block for the spoke virtual network linked to the forwarding ruleset."
  type        = string
  default     = "10.20.0.0/16"
}

variable "private_dns_zone_name" {
  description = "Sample Azure Private DNS zone linked to the hub virtual network."
  type        = string
  default     = "azure.corp.example"
}

variable "forwarding_domain_name" {
  description = "Dot-terminated domain suffix forwarded to the target DNS servers."
  type        = string
  default     = "onprem.corp.example."

  validation {
    condition     = endswith(var.forwarding_domain_name, ".")
    error_message = "forwarding_domain_name must end with a trailing dot (for example, onprem.corp.example.)."
  }
}

variable "onprem_dns_servers" {
  description = "Up to 6 target DNS server IPv4 addresses for the sample forwarding rule. Defaults use RFC 5737 documentation IPs."
  type        = list(string)
  default     = ["192.0.2.53", "198.51.100.53"]

  validation {
    condition     = length(var.onprem_dns_servers) >= 1 && length(var.onprem_dns_servers) <= 6
    error_message = "Azure DNS Private Resolver supports between 1 and 6 target DNS servers per forwarding rule."
  }
}

variable "inbound_ip_allocation_method" {
  description = "Inbound endpoint IP allocation method: Dynamic (assigns 5th IP, e.g. .4) or Static."
  type        = string
  default     = "Dynamic"

  validation {
    condition     = contains(["Dynamic", "Static"], var.inbound_ip_allocation_method)
    error_message = "inbound_ip_allocation_method must be Dynamic or Static."
  }
}

variable "inbound_static_ip" {
  description = "Optional static IPv4 address from inbound_subnet_prefix when inbound_ip_allocation_method is Static (cannot be a reserved Azure subnet IP)."
  type        = string
  default     = null
}

variable "tags" {
  description = "Resource tags applied to lab resources."
  type        = map(string)
  default = {
    environment = "lab"
    topic       = "azure-dns-private-resolver"
  }
}
