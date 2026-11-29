terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Dedicated lab resource group so everything can be destroyed cleanly.
resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location

  tags = {
    purpose = "defender-cloud-network-security-lab"
  }
}

resource "azurerm_virtual_network" "lab" {
  name                = "${var.prefix}-vnet"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = ["10.42.0.0/16"]
}

resource "azurerm_subnet" "lab" {
  name                 = "${var.prefix}-subnet"
  resource_group_name  = azurerm_resource_group.lab.name
  virtual_network_name = azurerm_virtual_network.lab.name
  address_prefixes     = ["10.42.1.0/24"]
}

# Standard Public IP attached to the lab VM NIC so Defender CSPM can detect
# direct internet exposure when the NSG allows inbound SSH from the internet.
resource "azurerm_public_ip" "lab" {
  name                = "${var.prefix}-pip"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# NSG toggled by var.allow_open_ssh:
#   true  (Phase 1 - Exposed) : allows TCP 22 from "*" (wide internet exposure)
#   false (Phase 2 - Fixed)   : restricts TCP 22 to var.trusted_admin_cidr only
resource "azurerm_network_security_group" "lab" {
  name                = "${var.prefix}-nsg"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  security_rule {
    name                       = var.allow_open_ssh ? "AllowSSH-Internet-Exposed" : "AllowSSH-TrustedAdminOnly"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = var.allow_open_ssh ? "*" : var.trusted_admin_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_network_interface" "lab" {
  name                = "${var.prefix}-nic"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.lab.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.lab.id
  }
}

resource "azurerm_network_interface_security_group_association" "lab" {
  network_interface_id      = azurerm_network_interface.lab.id
  network_security_group_id = azurerm_network_security_group.lab.id
}

resource "azurerm_linux_virtual_machine" "lab" {
  name                            = "${var.prefix}-vm"
  resource_group_name             = azurerm_resource_group.lab.name
  location                        = azurerm_resource_group.lab.location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true

  network_interface_ids = [
    azurerm_network_interface.lab.id,
  ]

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

# ==============================================================================
# OPT-IN ONLY: Paid Defender CSPM Plan (DEFAULT: DISABLED)
# ==============================================================================
# COST WARNING:
# Enabling Defender CSPM (resource_type = "CloudPosture", tier = "Standard")
# applies to the ENTIRE Azure subscription and bills per protected resource
# (VMs, VMSS, storage accounts with blob/file shares, databases, etc.).
# Keep enable_defender_cspm = false unless you intend to pay subscription-wide
# Defender CSPM charges. Note also that enabling AgentlessVmScanning requires
# Subscription Owner permissions.
# Deleting this resource resets CloudPosture to Free.
# ==============================================================================
resource "azurerm_security_center_subscription_pricing" "defender_cspm" {
  count         = var.enable_defender_cspm ? 1 : 0
  tier          = "Standard"
  resource_type = "CloudPosture"

  extension {
    name = "AgentlessVmScanning"
    additional_extension_properties = {
      ExclusionTags = "[]"
    }
  }
}
