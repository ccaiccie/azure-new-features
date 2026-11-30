locals {
  rg_name     = var.enable_resource_group ? azurerm_resource_group.lab[0].name : var.resource_group_name
  rg_location = var.enable_resource_group ? azurerm_resource_group.lab[0].location : var.location
}

resource "azurerm_resource_group" "lab" {
  count = var.enable_resource_group ? 1 : 0

  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Standard, zone-redundant IPv4 Public IP using Internet (ISP transit / hot-potato) routing.
# Changing ip_tags after creation forces a new resource in Azure.
resource "azurerm_public_ip" "internet" {
  count = var.enable_public_ip_internet ? 1 : 0

  name                = "${var.name_prefix}-pip-internet"
  resource_group_name = local.rg_name
  location            = local.rg_location
  allocation_method   = "Static"
  sku                 = "Standard"
  ip_version          = "IPv4"
  zones               = var.zones

  ip_tags = {
    RoutingPreference = "Internet"
  }

  tags = merge(var.tags, {
    routing_preference = "Internet"
  })
}

# Standard, zone-redundant IPv4 Public IP using the default Microsoft global network (cold-potato) routing.
resource "azurerm_public_ip" "microsoft" {
  count = var.enable_public_ip_microsoft ? 1 : 0

  name                = "${var.name_prefix}-pip-microsoft"
  resource_group_name = local.rg_name
  location            = local.rg_location
  allocation_method   = "Static"
  sku                 = "Standard"
  ip_version          = "IPv4"
  zones               = var.zones

  tags = merge(var.tags, {
    routing_preference = "MicrosoftNetwork"
  })
}

# Optional Standard IPv4 Public IP Prefix (/31 = 2 addresses).
# Note: hashicorp/azurerm does not currently expose an ip_tags argument on
# azurerm_public_ip_prefix (unlike azurerm_public_ip). A prefix created here
# uses the default Microsoft global network routing; to create an Internet-routed
# Public IP Prefix, use Azure CLI (--ip-tags RoutingPreference=Internet) or Azure Portal.
resource "azurerm_public_ip_prefix" "lab_prefix" {
  count = var.enable_public_ip_prefix ? 1 : 0

  name                = "${var.name_prefix}-prefix"
  resource_group_name = local.rg_name
  location            = local.rg_location
  sku                 = "Standard"
  ip_version          = "IPv4"
  prefix_length       = var.public_ip_prefix_length
  zones               = var.zones

  tags = merge(var.tags, {
    routing_preference = "MicrosoftNetwork"
  })
}
