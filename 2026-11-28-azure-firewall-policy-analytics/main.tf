resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
}

# Log Analytics workspace (no charge until data is ingested; ingestion and retention bill separately)
resource "azurerm_log_analytics_workspace" "lab" {
  name                = "${var.prefix}-law"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
}

# Firewall Policy (a policy associated with 0 or 1 firewall has no per-region policy fee)
resource "azurerm_firewall_policy" "lab" {
  name                = "${var.prefix}-policy"
  resource_group_name = azurerm_resource_group.lab.name
  location            = azurerm_resource_group.lab.location
  sku                 = var.firewall_sku_tier

  # Policy Analytics (insights) is OFF by default to avoid hourly billing ($0.34246/hr).
  # Set enable_policy_analytics = true only when actively testing.
  dynamic "insights" {
    for_each = var.enable_policy_analytics ? [1] : []
    content {
      enabled                            = true
      default_log_analytics_workspace_id = azurerm_log_analytics_workspace.lab.id
      retention_in_days                  = var.log_retention_days

      log_analytics_workspace {
        firewall_location = azurerm_resource_group.lab.location
        id                = azurerm_log_analytics_workspace.lab.id
      }
    }
  }
}

# Sample rule collection group so Policy Analytics has DNAT/Network/Application rules to evaluate
resource "azurerm_firewall_policy_rule_collection_group" "lab" {
  name               = "${var.prefix}-rcg"
  firewall_policy_id = azurerm_firewall_policy.lab.id
  priority           = 200

  network_rule_collection {
    name     = "allow-lab-dns"
    priority = 210
    action   = "Allow"

    rule {
      name                  = "allow-dns-udp"
      protocols             = ["UDP"]
      source_addresses      = ["10.20.0.0/16"]
      destination_addresses = ["168.63.129.16"]
      destination_ports     = ["53"]
    }
  }

  application_rule_collection {
    name     = "allow-lab-web"
    priority = 220
    action   = "Allow"

    rule {
      name             = "allow-ms-learn"
      source_addresses = ["10.20.0.0/16"]
      destination_fqdns = [
        "learn.microsoft.com"
      ]
      protocols {
        type = "Https"
        port = 443
      }
    }
  }
}

# ---------------------------------------------------------------------------
# OPT-IN ONLY: Live Azure Firewall + Diagnostic Settings
# Controlled by var.enable_azure_firewall (defaults to false).
# ---------------------------------------------------------------------------

resource "azurerm_virtual_network" "lab" {
  count               = var.enable_azure_firewall ? 1 : 0
  name                = "${var.prefix}-vnet"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = ["10.20.0.0/16"]
}

resource "azurerm_subnet" "firewall" {
  count                = var.enable_azure_firewall ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = ["10.20.1.0/26"]
}

# Required by Azure Firewall Basic SKU
resource "azurerm_subnet" "firewall_mgmt" {
  count                = var.enable_azure_firewall && var.firewall_sku_tier == "Basic" ? 1 : 0
  name                 = "AzureFirewallManagementSubnet"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = ["10.20.2.0/26"]
}

resource "azurerm_public_ip" "firewall" {
  count               = var.enable_azure_firewall ? 1 : 0
  name                = "${var.prefix}-fw-pip"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_public_ip" "firewall_mgmt" {
  count               = var.enable_azure_firewall && var.firewall_sku_tier == "Basic" ? 1 : 0
  name                = "${var.prefix}-fw-mgmt-pip"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_firewall" "lab" {
  count               = var.enable_azure_firewall ? 1 : 0
  name                = "${var.prefix}-fw"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.firewall_sku_tier
  firewall_policy_id  = azurerm_firewall_policy.lab.id

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = azurerm_subnet.firewall[0].id
    public_ip_address_id = azurerm_public_ip.firewall[0].id
  }

  dynamic "management_ip_configuration" {
    for_each = var.firewall_sku_tier == "Basic" ? [1] : []
    content {
      name                 = "fw-mgmt-ipconfig"
      subnet_id            = azurerm_subnet.firewall_mgmt[0].id
      public_ip_address_id = azurerm_public_ip.firewall_mgmt[0].id
    }
  }
}

# Resource-specific diagnostic setting pointing to the SAME Log Analytics workspace
resource "azurerm_monitor_diagnostic_setting" "firewall" {
  count                          = var.enable_azure_firewall ? 1 : 0
  name                           = "${var.prefix}-diag-resource-specific"
  target_resource_id             = azurerm_firewall.lab[0].id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.lab.id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "AZFWNetworkRuleAggregation"
  }

  enabled_log {
    category = "AZFWApplicationRuleAggregation"
  }

  enabled_log {
    category = "AZFWNatRuleAggregation"
  }

  enabled_log {
    category = "AZFWNetworkRule"
  }

  enabled_log {
    category = "AZFWApplicationRule"
  }

  enabled_log {
    category = "AZFWNatRule"
  }
}
