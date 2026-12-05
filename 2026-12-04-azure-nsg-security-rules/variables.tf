variable "subscription_id" {
  description = "Placeholder Azure subscription ID. Replace locally via TF_VAR_subscription_id or terraform.tfvars only if you opt in to deploy."
  type        = string
  default     = "00000000-0000-0000-0000-000000000000"
}

variable "enable_resource_group" {
  description = "Set to true to opt in to creating the resource group. Defaults to false so terraform apply creates nothing."
  type        = bool
  default     = false
}

variable "enable_network" {
  description = "Set to true to opt in to creating the virtual network and subnet (requires enable_resource_group = true)."
  type        = bool
  default     = false
}

variable "enable_nsg" {
  description = "Set to true to opt in to creating the network security group (requires enable_resource_group = true)."
  type        = bool
  default     = false
}

variable "enable_nsg_rules" {
  description = "Set to true to opt in to creating the sample custom NSG security rules (requires enable_nsg = true)."
  type        = bool
  default     = false
}

variable "enable_subnet_association" {
  description = "Set to true to opt in to associating the NSG with the subnet (requires enable_network = true and enable_nsg = true)."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the lab resources."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Name of the lab resource group."
  type        = string
  default     = "rg-nsg-rules-lab-example"
}

variable "vnet_name" {
  description = "Name of the lab virtual network."
  type        = string
  default     = "vnet-nsg-rules-lab-example"
}

variable "vnet_address_space" {
  description = "RFC 5737 documentation-range address space for the sample virtual network."
  type        = list(string)
  default     = ["192.0.2.0/24"]
}

variable "subnet_name" {
  description = "Name of the lab workload subnet."
  type        = string
  default     = "snet-app-example"
}

variable "subnet_address_prefixes" {
  description = "RFC 5737 documentation-range subnet prefix."
  type        = list(string)
  default     = ["192.0.2.0/26"]
}

variable "nsg_name" {
  description = "Name of the lab network security group."
  type        = string
  default     = "nsg-app-subnet-example"
}

variable "allowed_https_source_prefixes" {
  description = "Allowed source CIDR prefixes for inbound HTTPS (augmented rule example using RFC 5737 documentation ranges)."
  type        = list(string)
  default     = ["198.51.100.0/24", "203.0.113.0/24"]
}

variable "admin_source_address_prefix" {
  description = "Trusted source CIDR prefix for administrative access. Must never be a wildcard (0.0.0.0/0, *, Internet, or Any)."
  type        = string
  default     = "198.51.100.10/32"

  validation {
    condition     = !contains(["0.0.0.0/0", "*", "Internet", "Any", "any", "::/0"], trimspace(var.admin_source_address_prefix))
    error_message = "admin_source_address_prefix must not be a wildcard (0.0.0.0/0, *, Internet, Any, or ::/0). Restrict management traffic to a specific trusted CIDR or use Azure Bastion."
  }
}

variable "admin_destination_port" {
  description = "Sample destination port for the restricted administrative rule. Guarded together with admin_source_address_prefix."
  type        = string
  default     = "22"

  validation {
    condition = !(
      contains(["22", "3389"], trimspace(var.admin_destination_port)) &&
      contains(["0.0.0.0/0", "*", "Internet", "Any", "any", "::/0"], trimspace(var.admin_source_address_prefix))
    )
    error_message = "Ports 22 (SSH) and 3389 (RDP) must never be opened to a wildcard source address prefix."
  }
}

variable "storage_service_tag" {
  description = "Regional Azure Service Tag for outbound Storage traffic (example: Storage.EastUS2)."
  type        = string
  default     = "Storage.EastUS2"
}
