locals {
  create_network     = var.enable_network_foundation
  create_route_table = var.enable_network_foundation && var.enable_route_table_demo
  create_vms         = var.enable_network_foundation && var.enable_test_vms
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_network ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_network ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "workload" {
  count                = local.create_network ? 1 : 0
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.subnet_prefix]
}

# Custom route table modeled on the official Microsoft Learn tutorial:
# overrides 0.0.0.0/0 -> Internet with 0.0.0.0/0 -> VirtualAppliance (10.0.0.5).
resource "azurerm_route_table" "custom_udr" {
  count               = local.create_route_table ? 1 : 0
  name                = "rt-nexthop-demo"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags

  route {
    name                   = "route-default-to-nva"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.nva_private_ip
  }
}

resource "azurerm_subnet_route_table_association" "workload" {
  count          = local.create_route_table ? 1 : 0
  subnet_id      = azurerm_subnet.workload[0].id
  route_table_id = azurerm_route_table.custom_udr[0].id
}

# Optional test NICs and VMs (disabled by default; NO public IPs created).
resource "azurerm_network_interface" "source_vm" {
  count               = local.create_vms ? 1 : 0
  name                = "nic-myvm"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.workload[0].id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.vm_private_ip
  }
}

resource "azurerm_network_interface" "nva_vm" {
  count               = local.create_vms ? 1 : 0
  name                = "nic-mynva"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  # Intentionally false to mirror the official tutorial where myNVA does not forward traffic.
  ip_forwarding_enabled = false
  tags                  = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.workload[0].id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.nva_private_ip
  }
}

resource "azurerm_linux_virtual_machine" "source_vm" {
  count                           = local.create_vms ? 1 : 0
  name                            = "myVM"
  resource_group_name             = azurerm_resource_group.lab[0].name
  location                        = azurerm_resource_group.lab[0].location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.source_vm[0].id]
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

resource "azurerm_linux_virtual_machine" "nva_vm" {
  count                           = local.create_vms ? 1 : 0
  name                            = "myNVA"
  resource_group_name             = azurerm_resource_group.lab[0].name
  location                        = azurerm_resource_group.lab[0].location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.nva_vm[0].id]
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
