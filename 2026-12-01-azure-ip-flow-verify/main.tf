locals {
  create_network = var.enable_lab_network
  create_custom  = var.enable_lab_network && var.enable_custom_deny_rule
  create_vm      = var.enable_lab_network && var.enable_lab_vm
  create_watcher = var.enable_lab_network && var.enable_network_watcher
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_network ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_network ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "lab" {
  count                = local.create_network ? 1 : 0
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = var.subnet_address_prefixes
}

resource "azurerm_network_security_group" "lab" {
  count               = local.create_network ? 1 : 0
  name                = var.nsg_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
}

resource "azurerm_network_security_rule" "deny_doc_prefix_https" {
  count                       = local.create_custom ? 1 : 0
  name                        = "DenyDocPrefix443Out"
  priority                    = 200
  direction                   = "Outbound"
  access                      = "Deny"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "*"
  destination_address_prefix  = var.custom_deny_destination_prefix
  resource_group_name         = azurerm_resource_group.lab[0].name
  network_security_group_name = azurerm_network_security_group.lab[0].name
}

resource "azurerm_subnet_network_security_group_association" "lab" {
  count                     = local.create_network ? 1 : 0
  subnet_id                 = azurerm_subnet.lab[0].id
  network_security_group_id = azurerm_network_security_group.lab[0].id
}

resource "azurerm_network_interface" "lab" {
  count               = local.create_vm ? 1 : 0
  name                = "nic-${var.vm_name}"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lab[0].id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "lab" {
  count                           = local.create_vm ? 1 : 0
  name                            = var.vm_name
  resource_group_name             = azurerm_resource_group.lab[0].name
  location                        = azurerm_resource_group.lab[0].location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.lab[0].id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

resource "azurerm_network_watcher" "lab" {
  count               = local.create_watcher ? 1 : 0
  name                = "nw-${var.location}-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
}
