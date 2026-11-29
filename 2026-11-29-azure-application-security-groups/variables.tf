variable "resource_group_name" {
  description = "Name of the Azure resource group for the Application Security Groups lab."
  type        = string
  default     = "rg-asg-lab-01"
}

variable "location" {
  description = "Azure region for all lab resources."
  type        = string
  default     = "eastus2"
}

variable "vnet_address_space" {
  description = "Address space for the lab virtual network."
  type        = list(string)
  default     = ["10.40.0.0/16"]
}

variable "web_subnet_prefix" {
  description = "CIDR prefix for the web and logic tier subnet."
  type        = string
  default     = "10.40.1.0/24"
}

variable "data_subnet_prefix" {
  description = "CIDR prefix for the database tier subnet."
  type        = string
  default     = "10.40.2.0/24"
}

variable "enable_application_security_groups" {
  description = "Opt-in flag to create Application Security Groups (asg-web, asg-logic, asg-db) and sample NIC associations. Safe default is false."
  type        = bool
  default     = false
}

variable "enable_nsg_rules" {
  description = "Opt-in flag to create ASG-based Network Security Group rules. Requires enable_application_security_groups = true. Safe default is false."
  type        = bool
  default     = false
}

variable "enable_sample_nics" {
  description = "Opt-in flag to create three sample Network Interfaces (no billable VMs or Public IPs) to demonstrate NIC-to-ASG association. Safe default is false."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to lab resources."
  type        = map(string)
  default = {
    environment = "lab"
    topic       = "azure-application-security-groups"
    managed_by  = "terraform"
  }
}
