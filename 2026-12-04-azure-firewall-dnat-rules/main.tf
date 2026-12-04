locals {
  dnat_destination_ip = var.enable_public_ip ? azurerm_public_ip.firewall[0].ip_address : var.dnat_destination_address_placeholder
  firewall_private_ip = var.enable_firewall ? azurerm_firewall.this[0].ip_configuration[0].private_ip_address : "192.0.2.4"
}

resource "azurerm_resource_group" "this" {
  count    = var.enable_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "this" {
  count               = var.enable_resource_group && var.enable_network ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "firewall" {
  count                = var.enable_resource_group && var.enable_network ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.this[0].name
  virtual_network_name = azurerm_virtual_network.this[0].name
  address_prefixes     = [var.firewall_subnet_prefix]
}

resource "azurerm_subnet" "workload" {
  count                = var.enable_resource_group && var.enable_network ? 1 : 0
  name                 = var.workload_subnet_name
  resource_group_name  = azurerm_resource_group.this[0].name
  virtual_network_name = azurerm_virtual_network.this[0].name
  address_prefixes     = [var.workload_subnet_prefix]
}

resource "azurerm_public_ip" "firewall" {
  count               = var.enable_resource_group && var.enable_public_ip ? 1 : 0
  name                = var.public_ip_name
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_firewall_policy" "this" {
  count               = var.enable_resource_group && var.enable_firewall_policy ? 1 : 0
  name                = var.firewall_policy_name
  resource_group_name = azurerm_resource_group.this[0].name
  location            = azurerm_resource_group.this[0].location
  sku                 = var.firewall_sku_tier
}

resource "azurerm_firewall" "this" {
  count               = var.enable_resource_group && var.enable_network && var.enable_public_ip && var.enable_firewall_policy && var.enable_firewall ? 1 : 0
  name                = var.firewall_name
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.firewall_sku_tier
  firewall_policy_id  = azurerm_firewall_policy.this[0].id

  ip_configuration {
    name                 = "azfw-ipconfig-primary"
    subnet_id            = azurerm_subnet.firewall[0].id
    public_ip_address_id = azurerm_public_ip.firewall[0].id
  }
}

resource "azurerm_firewall_policy_rule_collection_group" "dnat" {
  count              = var.enable_resource_group && var.enable_firewall_policy && var.enable_dnat_rule_collection ? 1 : 0
  name               = var.rule_collection_group_name
  firewall_policy_id = azurerm_firewall_policy.this[0].id
  priority           = var.rule_collection_group_priority

  nat_rule_collection {
    name     = var.dnat_collection_name
    priority = var.dnat_collection_priority
    action   = "Dnat"

    rule {
      name                = var.dnat_rule_name
      protocols           = var.dnat_protocols
      source_addresses    = var.dnat_source_addresses
      destination_address = local.dnat_destination_ip
      destination_ports   = [var.dnat_destination_port]
      translated_address  = var.dnat_translated_address
      translated_port     = var.dnat_translated_port
    }
  }
}

resource "azurerm_route_table" "workload" {
  count               = var.enable_resource_group && var.enable_network && var.enable_backend_route ? 1 : 0
  name                = var.route_table_name
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name

  route {
    name                   = "default-to-azfw"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = local.firewall_private_ip
  }
}

resource "azurerm_subnet_route_table_association" "workload" {
  count          = var.enable_resource_group && var.enable_network && var.enable_backend_route ? 1 : 0
  subnet_id      = azurerm_subnet.workload[0].id
  route_table_id = azurerm_route_table.workload[0].id
}
