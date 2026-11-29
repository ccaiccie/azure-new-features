locals {
  create_asgs  = var.enable_application_security_groups
  create_rules = var.enable_application_security_groups && var.enable_nsg_rules
  create_nics  = var.enable_application_security_groups && var.enable_sample_nics
}

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-asg-lab"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "web" {
  name                 = "snet-app-tier"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [var.web_subnet_prefix]
}

resource "azurerm_subnet" "data" {
  name                 = "snet-data-tier"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [var.data_subnet_prefix]
}

resource "azurerm_network_security_group" "lab" {
  name                = "nsg-asg-lab"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags
}

resource "azurerm_subnet_network_security_group_association" "web" {
  subnet_id                 = azurerm_subnet.web.id
  network_security_group_id = azurerm_network_security_group.lab.id
}

resource "azurerm_subnet_network_security_group_association" "data" {
  subnet_id                 = azurerm_subnet.data.id
  network_security_group_id = azurerm_network_security_group.lab.id
}

# ---------------------------------------------------------------------------
# Opt-in Application Security Groups (default: disabled)
# ---------------------------------------------------------------------------
resource "azurerm_application_security_group" "web" {
  count               = local.create_asgs ? 1 : 0
  name                = "AsgWeb"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags
}

resource "azurerm_application_security_group" "logic" {
  count               = local.create_asgs ? 1 : 0
  name                = "AsgLogic"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags
}

resource "azurerm_application_security_group" "db" {
  count               = local.create_asgs ? 1 : 0
  name                = "AsgDb"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags
}

# ---------------------------------------------------------------------------
# Opt-in sample NICs (all in the same VNet as required by official ASG rules)
# ---------------------------------------------------------------------------
resource "azurerm_network_interface" "web" {
  count               = local.create_nics ? 1 : 0
  name                = "nic-web-01"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.web.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface" "logic" {
  count               = local.create_nics ? 1 : 0
  name                = "nic-logic-01"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.web.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface" "db" {
  count               = local.create_nics ? 1 : 0
  name                = "nic-db-01"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.data.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_application_security_group_association" "web" {
  count                         = local.create_nics ? 1 : 0
  network_interface_id          = azurerm_network_interface.web[0].id
  application_security_group_id = azurerm_application_security_group.web[0].id
}

resource "azurerm_network_interface_application_security_group_association" "logic" {
  count                         = local.create_nics ? 1 : 0
  network_interface_id          = azurerm_network_interface.logic[0].id
  application_security_group_id = azurerm_application_security_group.logic[0].id
}

resource "azurerm_network_interface_application_security_group_association" "db" {
  count                         = local.create_nics ? 1 : 0
  network_interface_id          = azurerm_network_interface.db[0].id
  application_security_group_id = azurerm_application_security_group.db[0].id
}

# ---------------------------------------------------------------------------
# Opt-in NSG rules referencing ASGs (mirrors official Microsoft Learn pattern)
# ---------------------------------------------------------------------------
resource "azurerm_network_security_rule" "allow_http_inbound_internet" {
  count                                      = local.create_rules ? 1 : 0
  name                                       = "Allow-HTTP-Inbound-Internet"
  priority                                   = 100
  direction                                  = "Inbound"
  access                                     = "Allow"
  protocol                                   = "Tcp"
  source_port_range                          = "*"
  destination_port_range                     = "80"
  source_address_prefix                      = "Internet"
  destination_application_security_group_ids = [azurerm_application_security_group.web[0].id]
  resource_group_name                        = azurerm_resource_group.lab.name
  network_security_group_name                = azurerm_network_security_group.lab.name
}

resource "azurerm_network_security_rule" "allow_db_from_logic" {
  count                                      = local.create_rules ? 1 : 0
  name                                       = "Allow-Database-BusinessLogic"
  priority                                   = 110
  direction                                  = "Inbound"
  access                                     = "Allow"
  protocol                                   = "Tcp"
  source_port_range                          = "*"
  destination_port_range                     = "1433"
  source_application_security_group_ids      = [azurerm_application_security_group.logic[0].id]
  destination_application_security_group_ids = [azurerm_application_security_group.db[0].id]
  resource_group_name                        = azurerm_resource_group.lab.name
  network_security_group_name                = azurerm_network_security_group.lab.name
}

resource "azurerm_network_security_rule" "deny_db_all" {
  count                                      = local.create_rules ? 1 : 0
  name                                       = "Deny-Database-All"
  priority                                   = 120
  direction                                  = "Inbound"
  access                                     = "Deny"
  protocol                                   = "*"
  source_port_range                          = "*"
  destination_port_range                     = "1433"
  source_address_prefix                      = "*"
  destination_application_security_group_ids = [azurerm_application_security_group.db[0].id]
  resource_group_name                        = azurerm_resource_group.lab.name
  network_security_group_name                = azurerm_network_security_group.lab.name
}
