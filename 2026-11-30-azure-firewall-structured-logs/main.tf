locals {
  any_resource_enabled = (
    var.enable_lab_network ||
    var.enable_log_analytics_workspace ||
    var.enable_storage_destination ||
    var.enable_eventhub_destination
  )

  any_destination_enabled = (
    var.enable_log_analytics_workspace ||
    var.enable_storage_destination ||
    var.enable_eventhub_destination
  )

  create_structured_diag = (
    var.enable_lab_network &&
    var.enable_structured_logs_diagnostic_setting &&
    local.any_destination_enabled
  )

  create_legacy_diag = (
    var.enable_lab_network &&
    var.enable_legacy_diagnostics_setting &&
    var.enable_log_analytics_workspace
  )
}

resource "random_string" "suffix" {
  count   = local.any_resource_enabled ? 1 : 0
  length  = 6
  upper   = false
  special = false
}

# ==============================================================================
# RESOURCE GROUP (ONLY CREATED IF AT LEAST ONE OPT-IN FLAG IS TRUE)
# ==============================================================================

resource "azurerm_resource_group" "lab" {
  count    = local.any_resource_enabled ? 1 : 0
  name     = "${var.prefix}-rg-${random_string.suffix[0].result}"
  location = var.location
  tags     = var.tags
}

# ==============================================================================
# OPT-IN FIREWALL NETWORKING (enable_lab_network = true)
# ==============================================================================

resource "azurerm_virtual_network" "hub" {
  count               = var.enable_lab_network ? 1 : 0
  name                = "${var.prefix}-vnet"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.42.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "firewall" {
  count                = var.enable_lab_network ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = ["10.42.1.0/26"]
}

resource "azurerm_public_ip" "firewall" {
  count               = var.enable_lab_network ? 1 : 0
  name                = "${var.prefix}-fw-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall" "lab" {
  count               = var.enable_lab_network ? 1 : 0
  name                = "${var.prefix}-azfw"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.firewall_sku_tier
  tags                = var.tags

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = azurerm_subnet.firewall[0].id
    public_ip_address_id = azurerm_public_ip.firewall[0].id
  }
}

# ==============================================================================
# OPT-IN DESTINATIONS: LOG ANALYTICS, STORAGE ACCOUNT, EVENT HUBS
# ==============================================================================

resource "azurerm_log_analytics_workspace" "lab" {
  count               = var.enable_log_analytics_workspace ? 1 : 0
  name                = "${var.prefix}-law-${random_string.suffix[0].result}"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_storage_account" "logs" {
  count                    = var.enable_storage_destination ? 1 : 0
  name                     = replace("${substr(replace(var.prefix, "-", ""), 0, 12)}logs${random_string.suffix[0].result}", "/[^a-z0-9]/", "")
  resource_group_name      = azurerm_resource_group.lab[0].name
  location                 = azurerm_resource_group.lab[0].location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  min_tls_version          = "TLS1_2"
  tags                     = var.tags
}

resource "azurerm_eventhub_namespace" "logs" {
  count               = var.enable_eventhub_destination ? 1 : 0
  name                = "${var.prefix}-ehns-${random_string.suffix[0].result}"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "Standard"
  capacity            = 1
  tags                = var.tags
}

resource "azurerm_eventhub_namespace_authorization_rule" "logs" {
  count               = var.enable_eventhub_destination ? 1 : 0
  name                = "diag-send-rule"
  namespace_name      = azurerm_eventhub_namespace.logs[0].name
  resource_group_name = azurerm_resource_group.lab[0].name
  listen              = false
  send                = true
  manage              = false
}

# ==============================================================================
# OPT-IN DIAGNOSTIC SETTING 1: RESOURCE-SPECIFIC STRUCTURED LOGS (RECOMMENDED)
# ==============================================================================

resource "azurerm_monitor_diagnostic_setting" "structured_logs" {
  count                          = local.create_structured_diag ? 1 : 0
  name                           = "${var.prefix}-resource-specific-diag"
  target_resource_id             = azurerm_firewall.lab[0].id
  log_analytics_workspace_id     = var.enable_log_analytics_workspace ? azurerm_log_analytics_workspace.lab[0].id : null
  log_analytics_destination_type = var.enable_log_analytics_workspace ? "Dedicated" : null
  storage_account_id             = var.enable_storage_destination ? azurerm_storage_account.logs[0].id : null
  eventhub_authorization_rule_id = var.enable_eventhub_destination ? azurerm_eventhub_namespace_authorization_rule.logs[0].id : null

  dynamic "enabled_log" {
    for_each = toset(var.structured_log_categories)
    content {
      category = enabled_log.value
    }
  }

  enabled_metric {
    category = "AllMetrics"
  }
}

# ==============================================================================
# OPT-IN DIAGNOSTIC SETTING 2: LEGACY AZURE DIAGNOSTICS MODE (OPTIONAL COMPARE)
# Official docs: If you need both sets of logs, create at least two diagnostic
# settings per firewall.
# ==============================================================================

resource "azurerm_monitor_diagnostic_setting" "legacy_diagnostics" {
  count                          = local.create_legacy_diag ? 1 : 0
  name                           = "${var.prefix}-legacy-azurediagnostics"
  target_resource_id             = azurerm_firewall.lab[0].id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.lab[0].id
  log_analytics_destination_type = "AzureDiagnostics"

  enabled_log {
    category = "AzureFirewallNetworkRule"
  }

  enabled_log {
    category = "AzureFirewallApplicationRule"
  }

  enabled_log {
    category = "AzureFirewallDnsProxy"
  }
}
