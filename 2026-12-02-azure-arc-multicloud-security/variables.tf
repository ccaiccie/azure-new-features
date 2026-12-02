variable "subscription_id" {
  description = "Target Azure subscription ID for opt-in deployment. Leave empty for offline validation and planning."
  type        = string
  default     = ""
}

variable "location" {
  description = "Supported Azure region for governance resources (for example, eastus, westus2, or westeurope)."
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group for Arc governance resources when opt-in creation is enabled."
  type        = string
  default     = "rg-arc-multicloud-security-lab"
}

variable "tags" {
  description = "Resource tags applied to opt-in Azure resources."
  type        = map(string)
  default = {
    environment = "lab"
    workload    = "azure-arc-multicloud-security"
    managed_by  = "terraform"
  }
}

# ==============================================================================
# Safe-by-default opt-in flags
# Every enable_* flag defaults to false so terraform apply creates zero
# billable resources unless the student explicitly opts in.
# ==============================================================================

variable "enable_resource_group" {
  description = "Opt-in flag to create the Azure resource group for this lab. Defaults to false."
  type        = bool
  default     = false
}

variable "enable_arc_private_link_scope" {
  description = "Opt-in flag to create an Azure Arc Private Link Scope resource. Defaults to false."
  type        = bool
  default     = false
}

variable "arc_private_link_scope_name" {
  description = "Name of the Azure Arc Private Link Scope when enable_arc_private_link_scope is true."
  type        = string
  default     = "pls-arc-multicloud-lab"
}

variable "arc_pls_public_network_access_enabled" {
  description = "Controls whether public network access is allowed on the Azure Arc Private Link Scope."
  type        = bool
  default     = true
}

variable "enable_policy_assignment" {
  description = "Opt-in flag to assign an audit Security Baseline or Machine Configuration policy at subscription scope. Defaults to false."
  type        = bool
  default     = false
}

variable "policy_assignment_name" {
  description = "Name of the subscription-scope Azure Policy assignment when enable_policy_assignment is true."
  type        = string
  default     = "arc-multicloud-baseline-audit"
}

variable "policy_definition_id" {
  description = "Azure Policy definition or initiative ID to assign at subscription scope when enable_policy_assignment is true."
  type        = string
  default     = ""
}
