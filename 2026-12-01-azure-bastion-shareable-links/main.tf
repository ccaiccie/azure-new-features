locals {
  create_network = var.enable_lab_network
  create_bastion = var.enable_lab_network && var.enable_bastion_host
  create_demo_vm = var.enable_lab_network && var.enable_demo_vm
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_network ? 1 : 0
  name     = "${var.name_prefix}-rg"
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_network ? 1 : 0
  name                = "${var.name_prefix}-vnet"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = [var.vnet_address_space]
  tags                = var.tags
}

resource "azurerm_subnet" "bastion" {
  count                = local.create_network ? 1 : 0
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.bastion_subnet_prefix]
}

resource "azurerm_subnet" "workload" {
  count                = local.create_network ? 1 : 0
  name                 = "workload-subnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.workload_subnet_prefix]
}

resource "azurerm_public_ip" "bastion" {
  count               = local.create_bastion ? 1 : 0
  name                = "${var.name_prefix}-bastion-pip"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_bastion_host" "lab" {
  count                  = local.create_bastion ? 1 : 0
  name                   = "${var.name_prefix}-bastion"
  location               = azurerm_resource_group.lab[0].location
  resource_group_name    = azurerm_resource_group.lab[0].name
  sku                    = var.bastion_sku
  shareable_link_enabled = var.enable_shareable_links
  tags                   = var.tags

  ip_configuration {
    name                 = "bastion-ipcfg"
    subnet_id            = azurerm_subnet.bastion[0].id
    public_ip_address_id = azurerm_public_ip.bastion[0].id
  }
}

resource "azurerm_network_interface" "demo_vm" {
  count               = local.create_demo_vm ? 1 : 0
  name                = "${var.name_prefix}-vm-nic"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.workload[0].id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "demo_vm" {
  count                           = local.create_demo_vm ? 1 : 0
  name                            = "${var.name_prefix}-vm"
  resource_group_name             = azurerm_resource_group.lab[0].name
  location                        = azurerm_resource_group.lab[0].location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.demo_vm[0].id]
  tags                            = var.tags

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
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}
