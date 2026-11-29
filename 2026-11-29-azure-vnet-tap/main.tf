# Safe-by-default Azure Virtual Network TAP Lab
#
# With default flags (enable_vnet_tap = false, enable_collector = false,
# enable_source_vm = false), terraform apply creates ONLY the free networking
# foundation: Resource Group, Virtual Network, Subnets, and NSG (UDP 4789 rule).
#
# Note: The HashiCorp azurerm provider does not yet ship a native
# azurerm_virtual_network_tap resource (tracked in provider issue #2680),
# so this lab uses azurerm for VNet/NSG/VM/ILB resources and Microsoft's
# official Azure/azapi provider for Microsoft.Network/virtualNetworkTaps
# and Microsoft.Network/networkInterfaces/tapConfigurations.

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-tap-lab"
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

resource "azurerm_subnet" "collector" {
  name                 = "snet-collector"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = [var.collector_subnet_prefix]
}

# Allow VXLAN mirrored traffic (UDP 4789 by default) into the collector subnet.
resource "azurerm_network_security_group" "collector" {
  name                = "nsg-collector-tap"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  security_rule {
    name                       = "Allow-VXLAN-VTAP-Inbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Udp"
    source_port_range          = "*"
    destination_port_range     = tostring(var.tap_vxlan_port)
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }
}

resource "azurerm_subnet_network_security_group_association" "collector" {
  subnet_id                 = azurerm_subnet.collector.id
  network_security_group_id = azurerm_network_security_group.collector.id
}

# ---------------------------------------------------------------------------
# Optional Source VM + NIC (billable only when enable_source_vm = true)
# ---------------------------------------------------------------------------
resource "azurerm_network_interface" "source" {
  count               = var.enable_source_vm ? 1 : 0
  name                = "nic-source-vm"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.workload.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "source" {
  count               = var.enable_source_vm ? 1 : 0
  name                = "vm-source-workload"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  size                = var.vm_size
  admin_username      = var.admin_username
  tags                = var.tags

  network_interface_ids = [azurerm_network_interface.source[0].id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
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

# ---------------------------------------------------------------------------
# Optional Collector VM + NIC + Optional Standard ILB (billable only when
# enable_collector = true)
# ---------------------------------------------------------------------------
resource "azurerm_network_interface" "collector" {
  count               = var.enable_collector ? 1 : 0
  name                = "nic-collector-nva"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  tags                = var.tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.collector.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "collector" {
  count               = var.enable_collector ? 1 : 0
  name                = "vm-collector-nva"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  size                = var.vm_size
  admin_username      = var.admin_username
  tags                = var.tags

  network_interface_ids = [azurerm_network_interface.collector[0].id]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key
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

resource "azurerm_lb" "collector_ilb" {
  count               = (var.enable_collector && var.collector_use_ilb) ? 1 : 0
  name                = "ilb-collector-tap"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                          = "frontendipconfig1"
    subnet_id                     = azurerm_subnet.collector.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_lb_backend_address_pool" "collector_pool" {
  count           = (var.enable_collector && var.collector_use_ilb) ? 1 : 0
  name            = "bepool-collectors"
  loadbalancer_id = azurerm_lb.collector_ilb[0].id
}

resource "azurerm_network_interface_backend_address_pool_association" "collector_assoc" {
  count                   = (var.enable_collector && var.collector_use_ilb) ? 1 : 0
  network_interface_id    = azurerm_network_interface.collector[0].id
  ip_configuration_name   = "ipconfig1"
  backend_address_pool_id = azurerm_lb_backend_address_pool.collector_pool[0].id
}

# ---------------------------------------------------------------------------
# Optional Virtual Network TAP via official Azure/azapi provider
# (billable only when enable_vnet_tap = true and enable_collector = true)
# ---------------------------------------------------------------------------
locals {
  tap_destination_body = var.enable_collector ? (
    var.collector_use_ilb ? {
      destinationLoadBalancerFrontEndIPConfiguration = {
        id = azurerm_lb.collector_ilb[0].frontend_ip_configuration[0].id
      }
      port = var.tap_vxlan_port
    } : {
      destinationNetworkInterfaceIPConfiguration = {
        id = "${azurerm_network_interface.collector[0].id}/ipConfigurations/ipconfig1"
      }
      port = var.tap_vxlan_port
    }
  ) : {}
}

resource "azapi_resource" "vnet_tap" {
  count     = (var.enable_vnet_tap && var.enable_collector) ? 1 : 0
  type      = "Microsoft.Network/virtualNetworkTaps@2024-05-01"
  name      = "vtap-lab-collector"
  location  = azurerm_resource_group.lab.location
  parent_id = azurerm_resource_group.lab.id
  tags      = var.tags

  body = {
    properties = local.tap_destination_body
  }
}

# Note on Public Preview FastPath requirement:
# Before attaching a TAP configuration to a source VM NIC for the first time,
# Microsoft Learn requires deploying the Virtual Network TAP resource first,
# then stopping (deallocating) and starting the source VM once.
# You can attach the NIC TAP configuration with Azure CLI (see tap-cli.sh)
# after that one-time deallocate/start step, or enable it in Terraform once
# the source VM has been restarted.
