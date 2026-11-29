locals {
  is_developer       = var.enable_bastion && var.bastion_sku == "Developer"
  is_dedicated       = var.enable_bastion && var.bastion_sku != "Developer"
  is_standard_or_up  = contains(["Standard", "Premium"], var.bastion_sku)
  is_premium         = var.bastion_sku == "Premium"
  deploy_private     = local.is_dedicated && local.is_premium && var.enable_private_only
  needs_public_ip    = local.is_dedicated && !local.deploy_private
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = var.vnet_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "workload" {
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [var.workload_subnet_prefix]
}

# Dedicated SKUs (Basic, Standard, Premium) require a subnet named exactly AzureBastionSubnet (/26 or larger).
resource "azurerm_subnet" "bastion" {
  count                = local.is_dedicated ? 1 : 0
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [var.bastion_subnet_prefix]
}

# Basic and Standard require a Standard SKU, Static Public IP. Premium omits it for private-only mode.
resource "azurerm_public_ip" "bastion" {
  count               = local.needs_public_ip ? 1 : 0
  name                = "${var.bastion_name}-pip"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

# Option A: Free Developer SKU (shared infrastructure, no AzureBastionSubnet, no Public IP).
resource "azurerm_bastion_host" "developer" {
  count               = local.is_developer ? 1 : 0
  name                = var.bastion_name
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "Developer"
  virtual_network_id  = azurerm_virtual_network.lab.id
  tags                = var.tags
}

# Option B: Paid Dedicated SKUs (Basic, Standard, or Premium).
# COST WARNING: Bills hourly from deployment until destroyed.
resource "azurerm_bastion_host" "dedicated" {
  count                     = local.is_dedicated ? 1 : 0
  name                      = var.bastion_name
  location                  = azurerm_resource_group.lab.location
  resource_group_name       = azurerm_resource_group.lab.name
  sku                       = var.bastion_sku
  scale_units               = var.bastion_sku == "Basic" ? 2 : var.bastion_scale_units
  tunneling_enabled         = local.is_standard_or_up ? var.enable_tunneling : false
  ip_connect_enabled        = local.is_standard_or_up ? var.enable_ip_connect : false
  shareable_link_enabled    = local.is_standard_or_up ? var.enable_shareable_link : false
  file_copy_enabled         = local.is_standard_or_up ? var.enable_file_copy : false
  session_recording_enabled = local.is_premium ? var.enable_session_recording : false
  tags                      = var.tags

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.bastion[0].id
    public_ip_address_id = local.needs_public_ip ? azurerm_public_ip.bastion[0].id : null
  }
}
