variable "enable_resource_group" {
  description = "Opt-in flag to create the sandbox resource group. Defaults to false for zero-cost safety."
  type        = bool
  default     = false
}

variable "enable_network_and_lb" {
  description = "Opt-in flag to create the VNet, subnet, NSG, Standard Public IP, Standard Load Balancer, and backend pool. Requires enable_resource_group = true."
  type        = bool
  default     = false
}

variable "enable_single_vm_nat_rule" {
  description = "Opt-in flag to create an Inbound NAT rule V1 (1:1 single-VM port mapping). Requires enable_network_and_lb = true."
  type        = bool
  default     = false
}

variable "enable_backend_pool_nat_rule" {
  description = "Opt-in flag to create an Inbound NAT rule V2 (backend-pool frontend port range mapping). Requires enable_network_and_lb = true."
  type        = bool
  default     = false
}

variable "enable_sample_vm" {
  description = "Opt-in flag to create one sample Linux VM (without a direct public IP) and attach it to the backend pool and V1 NAT rule. Requires enable_network_and_lb = true and a non-empty ssh_public_key."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the sandbox lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the isolated sandbox resource group."
  type        = string
  default     = "rg-lb-inbound-nat-lab"
}

variable "allowed_source_cidr" {
  description = "Single-host or narrow CIDR allowed through the lab NSG (replace the RFC 5737 documentation IP with your own /32 before opting in)."
  type        = string
  default     = "203.0.113.10/32"
}

variable "single_vm_frontend_port" {
  description = "Frontend TCP port for the Inbound NAT rule V1 single-VM mapping (tutorial example uses 221)."
  type        = number
  default     = 221
}

variable "single_vm_backend_port" {
  description = "Backend TCP port on the target VM for the Inbound NAT rule V1 mapping."
  type        = number
  default     = 22
}

variable "pool_frontend_port_start" {
  description = "Start of the preallocated frontend port range for the Inbound NAT rule V2 backend-pool mapping."
  type        = number
  default     = 500
}

variable "pool_frontend_port_end" {
  description = "End of the preallocated frontend port range for the Inbound NAT rule V2 backend-pool mapping."
  type        = number
  default     = 519
}

variable "pool_backend_port" {
  description = "Backend TCP port for the Inbound NAT rule V2 backend-pool mapping."
  type        = number
  default     = 443
}

variable "idle_timeout_minutes" {
  description = "Idle timeout in minutes for inbound NAT rules (default 4 minutes per official docs)."
  type        = number
  default     = 4
}

variable "vm_size" {
  description = "VM size if enable_sample_vm is set to true."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "Linux administrator username if enable_sample_vm is set to true."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key string used only when enable_sample_vm = true. Leave empty when disabled."
  type        = string
  default     = ""
}
