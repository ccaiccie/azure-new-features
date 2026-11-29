variable "enable_network" {
  description = "Safety flag. Keep false by default so terraform apply creates zero billable VMs, extensions, or Log Analytics workspaces."
  type        = bool
  default     = false
}

variable "enable_connection_monitor" {
  description = "Safety flag. Set true (alongside enable_network = true) to create the Connection Monitor and metric alert."
  type        = bool
  default     = false
}

variable "location" {
  description = "Azure region for the lab resources."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Resource group name for the Connection Monitor lab."
  type        = string
  default     = "rg-connmon-lab"
}

variable "network_watcher_name" {
  description = "Name of the Network Watcher resource in the target region."
  type        = string
  default     = "nw-connmon-lab-eastus"
}

variable "admin_username" {
  description = "Admin username for the Linux source VM."
  type        = string
  default     = "azureuser"
}

variable "ssh_public_key" {
  description = "SSH public key string for the Linux source VM. Required only when enable_network = true."
  type        = string
  default     = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIExamplePlaceholderKeyReplaceBeforeApply lab@example"
}

variable "vm_size" {
  description = "VM size for the Linux source VM."
  type        = string
  default     = "Standard_B1s"
}

variable "destination_fqdn" {
  description = "External FQDN destination for the TCP reachability test."
  type        = string
  default     = "learn.microsoft.com"
}

variable "test_frequency_seconds" {
  description = "Probe interval in seconds for the test configuration."
  type        = number
  default     = 60
}

variable "failed_percent_threshold" {
  description = "Maximum allowed failed check percentage before a test is marked failed."
  type        = number
  default     = 10
}

variable "rtt_ms_threshold" {
  description = "Maximum allowed round-trip time in milliseconds before a test is marked failed."
  type        = number
  default     = 50
}
