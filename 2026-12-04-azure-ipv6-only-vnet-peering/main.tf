locals {
  create_rg      = var.enable_resource_group
  create_vnets   = var.enable_resource_group && var.enable_vnets
  create_peering = local.create_vnets && var.enable_ipv6_only_peering
  create_vms     = local.create_vnets && var.enable_test_vms
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location

  tags = {
    lab     = "azure-ipv6-only-vnet-peering"
    preview = "AllowVnetIPv6OnlyPeering"
  }
}

# VNet 1: dual-stack with overlapping IPv4 (10.1.0.0/16) and unique IPv6 (fd00:db8:1::/48)
resource "azurerm_virtual_network" "vnet1" {
  count               = local.create_vnets ? 1 : 0
  name                = var.vnet1_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = [var.overlapping_ipv4_cidr, var.vnet1_ipv6_cidr]
}

resource "azurerm_subnet" "vnet1_workload" {
  count                = local.create_vnets ? 1 : 0
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.vnet1[0].name
  address_prefixes     = [var.overlapping_ipv4_subnet_cidr, var.vnet1_ipv6_subnet_cidr]
}

# VNet 2: dual-stack with the SAME overlapping IPv4 (10.1.0.0/16) and unique IPv6 (fd00:db8:2::/48)
resource "azurerm_virtual_network" "vnet2" {
  count               = local.create_vnets ? 1 : 0
  name                = var.vnet2_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = [var.overlapping_ipv4_cidr, var.vnet2_ipv6_cidr]
}

resource "azurerm_subnet" "vnet2_workload" {
  count                = local.create_vnets ? 1 : 0
  name                 = "snet-workload"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.vnet2[0].name
  address_prefixes     = [var.overlapping_ipv4_subnet_cidr, var.vnet2_ipv6_subnet_cidr]
}

# Bidirectional IPv6-only VNet peering (public preview).
# Prerequisite: register AllowVnetIPv6OnlyPeering under Microsoft.Network in each participating subscription.
# Both directions must set only_ipv6_peering_enabled = true; mode cannot be changed in place after creation.
resource "azurerm_virtual_network_peering" "vnet1_to_vnet2" {
  count                        = local.create_peering ? 1 : 0
  name                         = "${var.vnet1_name}-to-${var.vnet2_name}"
  resource_group_name          = azurerm_resource_group.lab[0].name
  virtual_network_name         = azurerm_virtual_network.vnet1[0].name
  remote_virtual_network_id    = azurerm_virtual_network.vnet2[0].id
  allow_virtual_network_access = true
  only_ipv6_peering_enabled    = true
}

resource "azurerm_virtual_network_peering" "vnet2_to_vnet1" {
  count                        = local.create_peering ? 1 : 0
  name                         = "${var.vnet2_name}-to-${var.vnet1_name}"
  resource_group_name          = azurerm_resource_group.lab[0].name
  virtual_network_name         = azurerm_virtual_network.vnet2[0].name
  remote_virtual_network_id    = azurerm_virtual_network.vnet1[0].id
  allow_virtual_network_access = true
  only_ipv6_peering_enabled    = true
}

# Optional dual-stack NSG and test VMs (disabled by default; billable if enable_test_vms = true)
resource "azurerm_network_security_group" "test_nsg" {
  count               = local.create_vms ? 1 : 0
  name                = "nsg-ipv6-peering-test"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  security_rule {
    name                       = "Allow-IPv6-Peering-TCP-22"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefixes    = [var.vnet1_ipv6_cidr, var.vnet2_ipv6_cidr]
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface" "vm1_nic" {
  count               = local.create_vms ? 1 : 0
  name                = "nic-vm1-dualstack"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  ip_configuration {
    name                          = "ipconfig-v4"
    subnet_id                     = azurerm_subnet.vnet1_workload[0].id
    private_ip_address_version    = "IPv4"
    private_ip_address_allocation = "Dynamic"
    primary                       = true
  }

  ip_configuration {
    name                          = "ipconfig-v6"
    subnet_id                     = azurerm_subnet.vnet1_workload[0].id
    private_ip_address_version    = "IPv6"
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface" "vm2_nic" {
  count               = local.create_vms ? 1 : 0
  name                = "nic-vm2-dualstack"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  ip_configuration {
    name                          = "ipconfig-v4"
    subnet_id                     = azurerm_subnet.vnet2_workload[0].id
    private_ip_address_version    = "IPv4"
    private_ip_address_allocation = "Dynamic"
    primary                       = true
  }

  ip_configuration {
    name                          = "ipconfig-v6"
    subnet_id                     = azurerm_subnet.vnet2_workload[0].id
    private_ip_address_version    = "IPv6"
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_security_group_association" "vm1_nsg" {
  count                     = local.create_vms ? 1 : 0
  network_interface_id      = azurerm_network_interface.vm1_nic[0].id
  network_security_group_id = azurerm_network_security_group.test_nsg[0].id
}

resource "azurerm_network_interface_security_group_association" "vm2_nsg" {
  count                     = local.create_vms ? 1 : 0
  network_interface_id      = azurerm_network_interface.vm2_nic[0].id
  network_security_group_id = azurerm_network_security_group.test_nsg[0].id
}

resource "azurerm_linux_virtual_machine" "vm1" {
  count                           = local.create_vms ? 1 : 0
  name                            = "vm-vnet1-test"
  resource_group_name             = azurerm_resource_group.lab[0].name
  location                        = azurerm_resource_group.lab[0].location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.vm1_nic[0].id]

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

resource "azurerm_linux_virtual_machine" "vm2" {
  count                           = local.create_vms ? 1 : 0
  name                            = "vm-vnet2-test"
  resource_group_name             = azurerm_resource_group.lab[0].name
  location                        = azurerm_resource_group.lab[0].location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.vm2_nic[0].id]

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
