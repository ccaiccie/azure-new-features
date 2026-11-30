locals {
  create_foundation = var.enable_network_foundation
  create_nic        = var.enable_network_foundation && var.enable_accelerated_nic
  create_vm         = var.enable_network_foundation && var.enable_accelerated_nic && var.enable_test_vm
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_foundation ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_foundation ? 1 : 0
  name                = var.vnet_name
  address_space       = var.vnet_address_space
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

resource "azurerm_subnet" "workloads" {
  count                = local.create_foundation ? 1 : 0
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.subnet_prefix]
}

# azurerm 4.x uses accelerated_networking_enabled and ip_forwarding_enabled
resource "azurerm_network_interface" "accelerated" {
  count                          = local.create_nic ? 1 : 0
  name                           = var.nic_name
  location                       = azurerm_resource_group.lab[0].location
  resource_group_name            = azurerm_resource_group.lab[0].name
  accelerated_networking_enabled = var.accelerated_networking_enabled
  ip_forwarding_enabled          = var.ip_forwarding_enabled
  tags                           = var.tags

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.workloads[0].id
    private_ip_address_allocation = "Dynamic"
  }
}

# BILLABLE OPT-IN ONLY: disabled by default (enable_test_vm = false).
# No Public IP is attached; use Azure Bastion or private VNet access if opted in.
resource "azurerm_linux_virtual_machine" "lab" {
  count               = local.create_vm ? 1 : 0
  name                = var.vm_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  size                = var.vm_size
  admin_username      = var.admin_username
  tags                = var.tags

  network_interface_ids = [
    azurerm_network_interface.accelerated[0].id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  lifecycle {
    precondition {
      condition     = length(trimspace(var.ssh_public_key)) > 0
      error_message = "Set ssh_public_key when enable_test_vm = true."
    }
  }
}
