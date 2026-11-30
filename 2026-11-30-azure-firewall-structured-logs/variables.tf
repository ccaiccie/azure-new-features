# ==============================================================================
# SAFE-BY-DEFAULT OPT-IN FLAGS (ALL DEFAULT TO false)
# Running `terraform apply` with defaults creates ZERO billable Azure resources.
# ==============================================================================

variable "enable_lab_network" {
  description = "Opt-in: create Resource Group, VNet, AzureFirewallSubnet, Public IP, and Azure Firewall. Incurs Azure Firewall hourly and data-processing charges when true."
  type        = bool
  default     = false
}

variable "enable_log_analytics_workspace" {
  description = "Opt-in: create a Log Analytics workspace for resource-specific structured log tables. Incurs Azure Monitor Logs ingestion and retention charges when true."
  type        = bool
  default     = false
}

variable "enable_storage_destination" {
  description = "Opt-in: create an Azure Storage account as an archive destination for diagnostic settings. Incurs Azure Storage charges when true."
  type        = bool
  default     = false
}

variable "enable_eventhub_destination" {
  description = "Opt-in: create an Azure Event Hubs namespace and authorization rule as a streaming destination. Incurs Event Hubs charges when true."
  type        = bool
  default     = false
}

variable "enable_structured_logs_diagnostic_setting" {
  description = "Opt-in: create an azurerm_monitor_diagnostic_setting configured for Resource-Specific tables (log_analytics_destination_type = Dedicated). Requires enable_lab_network = true and at least one destination enabled."
  type        = bool
  default     = false
}

variable "enable_legacy_diagnostics_setting" {
  description = "Opt-in: create a SECOND diagnostic setting for legacy AzureDiagnostics mode categories (AzureFirewallNetworkRule, AzureFirewallApplicationRule, AzureFirewallDnsProxy). Official docs state that if you need both sets of logs, you need at least two diagnostic settings per firewall."
  type        = bool
  default     = false
}

# ==============================================================================
# LAB PARAMETERS
# ==============================================================================

variable "location" {
  description = "Azure region for opt-in lab resources."
  type        = string
  default     = "eastus"
}

variable "prefix" {
  description = "Naming prefix for opt-in lab resources."
  type        = string
  default     = "azfw-slog-lab"
}

variable "firewall_sku_tier" {
  description = "Azure Firewall SKU tier (Basic, Standard, or Premium). Note: AZFWIdpsSignature requires Premium."
  type        = string
  default     = "Standard"

  validation {
    condition     = contains(["Basic", "Standard", "Premium"], var.firewall_sku_tier)
    error_message = "firewall_sku_tier must be Basic, Standard, or Premium."
  }
}

variable "structured_log_categories" {
  description = "Official Azure Firewall resource-specific diagnostic log categories to enable when enable_structured_logs_diagnostic_setting is true."
  type        = list(string)
  default = [
    "AZFWNetworkRule",
    "AZFWNatRule",
    "AZFWApplicationRule",
    "AZFWThreatIntel",
    "AZFWDnsQuery",
    "AZFWFqdnResolveFailure",
  ]
}

variable "tags" {
  description = "Tags applied to opt-in lab resources."
  type        = map(string)
  default = {
    lab     = "azure-firewall-structured-logs"
    managed = "terraform"
  }
}
