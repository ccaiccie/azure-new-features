locals {
  create_foundation = var.enable_network_foundation
  create_nsg        = var.enable_network_foundation && var.enable_nsg
  create_rt         = var.enable_network_foundation && var.enable_route_table
  create_pe         = var.enable_network_foundation && var.enable_private_endpoint
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_foundation ? 1 : 0
  name     = "${var.prefix}-rg"
  location = var.location
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_foundation ? 1 : 0
  name                = "${var.prefix}-vnet"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "pe" {
  count                             = local.create_foundation ? 1 : 0
  name                              = "snet-private-endpoints"
  resource_group_name               = azurerm_resource_group.lab[0].name
  virtual_network_name              = azurerm_virtual_network.lab[0].name
  address_prefixes                  = [var.pe_subnet_prefix]
  private_endpoint_network_policies = var.private_endpoint_network_policies
}

resource "azurerm_network_security_group" "pe" {
  count               = local.create_nsg ? 1 : 0
  name                = "${var.prefix}-pe-nsg"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  security_rule {
    name                       = "allow-client-https-to-pe"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.client_subnet_prefix
    destination_address_prefix = var.pe_subnet_prefix
  }

  security_rule {
    name                       = "deny-other-vnet-inbound"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = var.pe_subnet_prefix
  }
}

resource "azurerm_subnet_network_security_group_association" "pe" {
  count                     = local.create_nsg ? 1 : 0
  subnet_id                 = azurerm_subnet.pe[0].id
  network_security_group_id = azurerm_network_security_group.pe[0].id
}

resource "azurerm_route_table" "pe" {
  count               = local.create_rt ? 1 : 0
  name                = "${var.prefix}-pe-rt"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  route {
    name                   = "inspect-vnet-via-nva"
    address_prefix         = var.vnet_address_space[0]
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.nva_next_hop_ip
  }
}

resource "azurerm_subnet_route_table_association" "pe" {
  count          = local.create_rt ? 1 : 0
  subnet_id      = azurerm_subnet.pe[0].id
  route_table_id = azurerm_route_table.pe[0].id
}

resource "azurerm_storage_account" "demo" {
  count                         = local.create_pe ? 1 : 0
  name                          = var.storage_account_name
  resource_group_name           = azurerm_resource_group.lab[0].name
  location                      = azurerm_resource_group.lab[0].location
  account_tier                  = "Standard"
  account_replication_type      = "LRS"
  public_network_access_enabled = false
}

resource "azurerm_private_endpoint" "blob" {
  count               = local.create_pe ? 1 : 0
  name                = "${var.prefix}-blob-pe"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  subnet_id           = azurerm_subnet.pe[0].id

  private_service_connection {
    name                           = "${var.prefix}-blob-psc"
    private_connection_resource_id = azurerm_storage_account.demo[0].id
    is_manual_connection           = false
    subresource_names              = ["blob"]
  }
}
