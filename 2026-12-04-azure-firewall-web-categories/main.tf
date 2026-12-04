locals {
  create_rg     = var.enable_resource_group
  create_policy = var.enable_resource_group && var.enable_firewall_policy
  create_rcg    = local.create_policy && var.enable_rule_collection_group
  create_law    = var.enable_resource_group && var.enable_log_analytics
  create_fw     = local.create_policy && var.enable_firewall_instance

  common_tags = {
    lab   = "azure-firewall-web-categories"
    owner = "network-technician-lab"
  }
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_log_analytics_workspace" "lab" {
  count               = local.create_law ? 1 : 0
  name                = "law-azfw-webcat-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = local.common_tags
}

resource "azurerm_firewall_policy" "premium" {
  count               = local.create_policy ? 1 : 0
  name                = var.policy_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  sku                 = "Premium"
  tags                = local.common_tags
}

resource "azurerm_firewall_policy_rule_collection_group" "web_categories" {
  count              = local.create_rcg ? 1 : 0
  name               = var.rule_collection_group_name
  firewall_policy_id = azurerm_firewall_policy.premium[0].id
  priority           = 300

  # Lower priority number (100) is evaluated first: allow www.linkedin.com
  application_rule_collection {
    name     = "app-allow-linkedin-exception"
    priority = 100
    action   = "Allow"

    rule {
      name              = "allow-linkedin-fqdn"
      description       = "Official exception example: allow www.linkedin.com before denying SocialNetworking."
      source_addresses  = var.source_address_prefixes
      destination_fqdns = var.allowed_exception_fqdns

      protocols {
        type = "Http"
        port = 80
      }

      protocols {
        type = "Https"
        port = 443
      }
    }
  }

  # Higher priority number (200) is evaluated after 100: deny SocialNetworking
  application_rule_collection {
    name     = "app-deny-social-networking"
    priority = 200
    action   = "Deny"

    rule {
      name             = "deny-social-networking-category"
      description      = "Deny Social networking web category after the priority 100 exception."
      source_addresses = var.source_address_prefixes
      web_categories   = var.denied_web_categories

      protocols {
        type = "Http"
        port = 80
      }

      protocols {
        type = "Https"
        port = 443
      }
    }
  }
}

# Optional billable firewall instance (disabled by default: enable_firewall_instance = false)
resource "azurerm_virtual_network" "hub" {
  count               = local.create_fw ? 1 : 0
  name                = "vnet-azfw-webcat-hub"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["192.0.2.0/24"]
  tags                = local.common_tags
}

resource "azurerm_subnet" "firewall" {
  count                = local.create_fw ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = ["192.0.2.0/26"]
}

resource "azurerm_public_ip" "firewall" {
  count               = local.create_fw ? 1 : 0
  name                = "pip-azfw-webcat-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_firewall" "premium" {
  count               = local.create_fw ? 1 : 0
  name                = "afw-webcat-premium-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Premium"
  firewall_policy_id  = azurerm_firewall_policy.premium[0].id
  tags                = local.common_tags

  ip_configuration {
    name                 = "azfw-ipconfig"
    subnet_id            = azurerm_subnet.firewall[0].id
    public_ip_address_id = azurerm_public_ip.firewall[0].id
  }
}

resource "azurerm_monitor_diagnostic_setting" "firewall_logs" {
  count                          = local.create_fw && local.create_law ? 1 : 0
  name                           = "diag-azfw-application-rules"
  target_resource_id             = azurerm_firewall.premium[0].id
  log_analytics_workspace_id     = azurerm_log_analytics_workspace.lab[0].id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category = "AZFWApplicationRule"
  }
}
