locals {
  create_foundation = var.enable_network_foundation
  create_policy     = var.enable_network_foundation && var.enable_firewall_policy
  create_firewall   = local.create_policy && var.enable_firewall_basic
  create_udr        = local.create_firewall && var.enable_workload_udr
}

# ------------------------------------------------------------------------------
# 1. Network Foundation (RG, VNet, AzureFirewallSubnet, AzureFirewallManagementSubnet, Workload-SN)
# ------------------------------------------------------------------------------
resource "azurerm_resource_group" "lab" {
  count    = local.create_foundation ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_foundation ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "firewall" {
  count                = local.create_foundation ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.firewall_subnet_prefix]
}

resource "azurerm_subnet" "firewall_management" {
  count                = local.create_foundation ? 1 : 0
  name                 = "AzureFirewallManagementSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.management_subnet_prefix]
}

resource "azurerm_subnet" "workload" {
  count                = local.create_foundation ? 1 : 0
  name                 = "Workload-SN"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.workload_subnet_prefix]
}

# ------------------------------------------------------------------------------
# 2. Azure Firewall Policy (Basic SKU) & Sample Rule Collection Group
# ------------------------------------------------------------------------------
resource "azurerm_firewall_policy" "basic" {
  count                    = local.create_policy ? 1 : 0
  name                     = var.firewall_policy_name
  resource_group_name      = azurerm_resource_group.lab[0].name
  location                 = azurerm_resource_group.lab[0].location
  sku                      = "Basic"
  threat_intelligence_mode = "Alert"
  tags                     = var.tags
}

resource "azurerm_firewall_policy_rule_collection_group" "lab_rules" {
  count              = local.create_policy ? 1 : 0
  name               = "rcg-basic-lab-rules"
  firewall_policy_id = azurerm_firewall_policy.basic[0].id
  priority           = 200

  network_rule_collection {
    name     = "Net-Coll01"
    priority = 200
    action   = "Allow"

    rule {
      name                  = "Allow-DNS"
      protocols             = ["UDP"]
      source_addresses      = [var.workload_subnet_prefix]
      destination_addresses = ["209.244.0.3", "209.244.0.4"]
      destination_ports     = ["53"]
    }
  }

  application_rule_collection {
    name     = "App-Coll01"
    priority = 300
    action   = "Allow"

    rule {
      name             = "Allow-Example-Web"
      source_addresses = [var.workload_subnet_prefix]
      destination_fqdns = [
        "www.google.com"
      ]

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

# ------------------------------------------------------------------------------
# 3. Azure Firewall Basic + Mandatory Data & Management Public IPs (BILLABLE)
# ------------------------------------------------------------------------------
resource "azurerm_public_ip" "firewall_data" {
  count               = local.create_firewall ? 1 : 0
  name                = "${var.firewall_name}-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_public_ip" "firewall_mgmt" {
  count               = local.create_firewall ? 1 : 0
  name                = "${var.firewall_name}-mgmt-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall" "basic" {
  count               = local.create_firewall ? 1 : 0
  name                = var.firewall_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku_name            = "AZFW_VNet"
  sku_tier            = "Basic"
  firewall_policy_id  = azurerm_firewall_policy.basic[0].id
  tags                = var.tags

  ip_configuration {
    name                 = "fw-ip-config"
    subnet_id            = azurerm_subnet.firewall[0].id
    public_ip_address_id = azurerm_public_ip.firewall_data[0].id
  }

  management_ip_configuration {
    name                 = "fw-mgmt-ip-config"
    subnet_id            = azurerm_subnet.firewall_management[0].id
    public_ip_address_id = azurerm_public_ip.firewall_mgmt[0].id
  }
}

# ------------------------------------------------------------------------------
# 4. Default Route (UDR) on Workload-SN ONLY (never on Firewall subnets)
# ------------------------------------------------------------------------------
resource "azurerm_route_table" "workload" {
  count               = local.create_udr ? 1 : 0
  name                = "rt-workload-to-azfw"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags

  route {
    name                   = "fw-dg"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.basic[0].ip_configuration[0].private_ip_address
  }
}

resource "azurerm_subnet_route_table_association" "workload" {
  count          = local.create_udr ? 1 : 0
  subnet_id      = azurerm_subnet.workload[0].id
  route_table_id = azurerm_route_table.workload[0].id
}
