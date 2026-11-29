variable "location" {
  description = "Azure region for the lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the Resource Group for the private subnet lab."
  type        = string
  default     = "rg-private-subnet-lab"
}

variable "vnet_name" {
  description = "Name of the Virtual Network."
  type        = string
  default     = "vnet-private-subnet-lab"
}

variable "vnet_address_space" {
  description = "CIDR block for the Virtual Network (RFC 1918 private space)."
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "private_subnet_name" {
  description = "Name of the private subnet with default outbound access disabled."
  type        = string
  default     = "snet-workload-private"
}

variable "private_subnet_prefix" {
  description = "CIDR prefix for the private subnet."
  type        = string
  default     = "10.20.1.0/24"
}

variable "enable_nat_gateway" {
  description = "OPT-IN BILLABLE RESOURCES: Set to true only if you want to create a Standard Public IP (~$0.005/hr) and Standard NAT Gateway (~$0.045/hr + $0.045/GB in East US) and associate them with the private subnet. Default is false so terraform plan/apply creates zero billable resources."
  type        = bool
  default     = false
}

variable "nat_gateway_name" {
  description = "Name of the opt-in NAT Gateway (created only when enable_nat_gateway = true)."
  type        = string
  default     = "ng-private-subnet-lab"
}

variable "public_ip_name" {
  description = "Name of the opt-in Standard Static Public IP for NAT Gateway (created only when enable_nat_gateway = true)."
  type        = string
  default     = "pip-ng-private-subnet-lab"
}

variable "tags" {
  description = "Tags applied to all lab resources."
  type        = map(string)
  default = {
    lab     = "azure-private-subnets"
    managed = "terraform"
  }
}
