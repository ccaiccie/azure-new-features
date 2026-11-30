locals {
  create_rg       = var.enable_resource_group
  create_policy   = var.enable_resource_group && var.enable_firewall_policy
  create_hub      = var.enable_resource_group && var.enable_hub_network
  create_firewall = local.create_policy && local.create_hub && var.enable_azure_firewall
  create_rs       = local.create_hub && var.enable_route_server
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

# ---------------------------------------------------------------------------
# Azure Firewall Policy: official location for SNAT private IP ranges when
# using Firewall Policy (the firewall PrivateRange / AdditionalProperties
# setting is ignored on policy-associated firewalls).
# ---------------------------------------------------------------------------
resource "azurerm_firewall_policy" "lab" {
  count               = local.create_policy ? 1 : 0
  name                = var.firewall_policy_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  sku                 = var.firewall_policy_sku

  private_ip_ranges                 = var.snat_private_ip_ranges
  auto_learn_private_ranges_enabled = var.auto_learn_private_ranges_enabled
}

# ---------------------------------------------------------------------------
# Optional Hub VNet (created only when enable_hub_network = true)
# ---------------------------------------------------------------------------
resource "azurerm_virtual_network" "hub" {
  count               = local.create_hub ? 1 : 0
  name                = "vnet-azfw-snat-hub"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  address_space       = var.hub_vnet_address_space
}

resource "azurerm_subnet" "firewall" {
  count                = local.create_hub ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = [var.azure_firewall_subnet_prefix]
}

resource "azurerm_subnet" "route_server" {
  count                = local.create_hub ? 1 : 0
  name                 = "RouteServerSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.hub[0].name
  address_prefixes     = [var.route_server_subnet_prefix]
}

# ---------------------------------------------------------------------------
# Optional Azure Firewall (hourly-billed; disabled by default)
# Notice: no private_ip_ranges on azurerm_firewall — configured on Policy.
# ---------------------------------------------------------------------------
resource "azurerm_public_ip" "firewall" {
  count               = local.create_firewall ? 1 : 0
  name                = "pip-azfw-snat-lab"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_firewall" "lab" {
  count               = local.create_firewall ? 1 : 0
  name                = "afw-snat-lab"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  sku_name            = "AZFW_VNet"
  sku_tier            = var.firewall_policy_sku
  firewall_policy_id  = azurerm_firewall_policy.lab[0].id

  ip_configuration {
    name                 = "azfw-ipconfig"
    subnet_id            = azurerm_subnet.firewall[0].id
    public_ip_address_id = azurerm_public_ip.firewall[0].id
  }
}

# ---------------------------------------------------------------------------
# Optional Azure Route Server (hourly-billed; disabled by default)
# Required in the same VNet for VNet auto-learn SNAT routes.
# ---------------------------------------------------------------------------
resource "azurerm_public_ip" "route_server" {
  count               = local.create_rs ? 1 : 0
  name                = "pip-ars-snat-lab"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_route_server" "lab" {
  count                            = local.create_rs ? 1 : 0
  name                             = "ars-snat-lab"
  resource_group_name              = azurerm_resource_group.lab[0].name
  location                         = azurerm_resource_group.lab[0].location
  sku                              = "Standard"
  public_ip_address_id             = azurerm_public_ip.route_server[0].id
  subnet_id                        = azurerm_subnet.route_server[0].id
  branch_to_branch_traffic_enabled = true
}
