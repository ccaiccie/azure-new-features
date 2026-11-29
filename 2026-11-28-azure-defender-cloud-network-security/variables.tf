variable "location" {
  description = "Azure region for the lab resource group and VM."
  type        = string
  default     = "eastus2"
}

variable "resource_group_name" {
  description = "Dedicated resource group name for the Defender network security lab."
  type        = string
  default     = "rg-defender-netsec-lab"
}

variable "prefix" {
  description = "Naming prefix for lab networking and compute resources."
  type        = string
  default     = "defnetlab"
}

variable "vm_size" {
  description = "Small Azure VM size for the lab."
  type        = string
  default     = "Standard_B1s"
}

variable "admin_username" {
  description = "SSH admin username for the Linux lab VM."
  type        = string
  default     = "labadmin"
}

variable "ssh_public_key" {
  description = "SSH public key material (for example, contents of ~/.ssh/id_ed25519.pub)."
  type        = string
}

variable "allow_open_ssh" {
  description = "Phase 1 (true): opens TCP 22 to '*' so internet exposure is detected. Phase 2 (false): restricts TCP 22 to trusted_admin_cidr."
  type        = bool
  default     = true
}

variable "trusted_admin_cidr" {
  description = "RFC 5737 example CIDR used in Phase 2 (replace with your own admin egress IP/32 when testing)."
  type        = string
  default     = "198.51.100.10/32"
}

variable "enable_defender_cspm" {
  description = "OPT-IN ONLY (default false). Setting true enables paid Defender CSPM (CloudPosture = Standard) across the ENTIRE subscription and bills per protected resource."
  type        = bool
  default     = false
}
