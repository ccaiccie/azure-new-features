locals {
  create_rg      = var.enable_resource_group
  create_lb      = local.create_rg && var.enable_network_and_lb
  create_v1_rule = local.create_lb && var.enable_single_vm_nat_rule
  create_v2_rule = local.create_lb && var.enable_backend_pool_nat_rule
  create_vm      = local.create_lb && var.enable_sample_vm && length(trimspace(var.ssh_public_key)) > 0

  common_tags = {
    environment = "sandbox-lab"
    topic       = "azure-lb-inbound-nat-rules"
    managed_by  = "terraform"
  }
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_lb ? 1 : 0
  name                = "vnet-lb-nat-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.0.0.0/16"]
  tags                = local.common_tags
}

resource "azurerm_subnet" "backend" {
  count                = local.create_lb ? 1 : 0
  name                 = "backend-subnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = ["10.0.1.0/24"]
}

# Standard Load Balancer is secure by default: inbound traffic is blocked unless an NSG permits it.
resource "azurerm_network_security_group" "backend" {
  count               = local.create_lb ? 1 : 0
  name                = "nsg-lb-nat-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = local.common_tags

  security_rule {
    name                       = "AllowLabSshFromAdminCidr"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = tostring(var.single_vm_backend_port)
    source_address_prefix      = var.allowed_source_cidr
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "AllowLabHttpsFromAdminCidr"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = tostring(var.pool_backend_port)
    source_address_prefix      = var.allowed_source_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "backend" {
  count                     = local.create_lb ? 1 : 0
  subnet_id                 = azurerm_subnet.backend[0].id
  network_security_group_id = azurerm_network_security_group.backend[0].id
}

# Standard Public Load Balancer requires a Standard SKU Public IP.
resource "azurerm_public_ip" "lb_frontend" {
  count               = local.create_lb ? 1 : 0
  name                = "pip-lb-nat-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_lb" "lab" {
  count               = local.create_lb ? 1 : 0
  name                = "lb-inbound-nat-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "Standard"
  tags                = local.common_tags

  frontend_ip_configuration {
    name                 = "lb-frontend"
    public_ip_address_id = azurerm_public_ip.lb_frontend[0].id
  }
}

resource "azurerm_lb_backend_address_pool" "lab" {
  count           = local.create_lb ? 1 : 0
  loadbalancer_id = azurerm_lb.lab[0].id
  name            = "lb-backend-pool"
}

# Inbound NAT rule V1: 1:1 port mapping to a specific backend virtual machine NIC.
resource "azurerm_lb_nat_rule" "single_vm_v1" {
  count                          = local.create_v1_rule ? 1 : 0
  resource_group_name            = azurerm_resource_group.lab[0].name
  loadbalancer_id                = azurerm_lb.lab[0].id
  name                           = "lb-nat-rule-vm1-v1"
  protocol                       = "Tcp"
  frontend_port                  = var.single_vm_frontend_port
  backend_port                   = var.single_vm_backend_port
  frontend_ip_configuration_name = "lb-frontend"
  idle_timeout_in_minutes        = var.idle_timeout_minutes
  tcp_reset_enabled              = false
  floating_ip_enabled            = false
}

# Inbound NAT rule V2: preallocated frontend port range targeting the entire backend pool.
resource "azurerm_lb_nat_rule" "backend_pool_v2" {
  count                          = local.create_v2_rule ? 1 : 0
  resource_group_name            = azurerm_resource_group.lab[0].name
  loadbalancer_id                = azurerm_lb.lab[0].id
  name                           = "lb-nat-rule-pool-v2"
  protocol                       = "Tcp"
  frontend_port_start            = var.pool_frontend_port_start
  frontend_port_end              = var.pool_frontend_port_end
  backend_port                   = var.pool_backend_port
  backend_address_pool_id        = azurerm_lb_backend_address_pool.lab[0].id
  frontend_ip_configuration_name = "lb-frontend"
  idle_timeout_in_minutes        = var.idle_timeout_minutes
  tcp_reset_enabled              = false
  floating_ip_enabled            = false
}

# Optional sample VM with no direct public IP (reached only via the Load Balancer inbound NAT rule).
resource "azurerm_network_interface" "vm1" {
  count               = local.create_vm ? 1 : 0
  name                = "nic-lb-vm1"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = local.common_tags

  ip_configuration {
    name                          = "ipconfig1"
    subnet_id                     = azurerm_subnet.backend[0].id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_network_interface_backend_address_pool_association" "vm1" {
  count                   = local.create_vm ? 1 : 0
  network_interface_id    = azurerm_network_interface.vm1[0].id
  ip_configuration_name   = "ipconfig1"
  backend_address_pool_id = azurerm_lb_backend_address_pool.lab[0].id
}

resource "azurerm_network_interface_nat_rule_association" "vm1_v1" {
  count                 = local.create_vm && local.create_v1_rule ? 1 : 0
  network_interface_id  = azurerm_network_interface.vm1[0].id
  ip_configuration_name = "ipconfig1"
  nat_rule_id           = azurerm_lb_nat_rule.single_vm_v1[0].id
}

resource "azurerm_linux_virtual_machine" "vm1" {
  count                           = local.create_vm ? 1 : 0
  name                            = "lb-vm1"
  resource_group_name             = azurerm_resource_group.lab[0].name
  location                        = azurerm_resource_group.lab[0].location
  size                            = var.vm_size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.vm1[0].id]
  tags                            = local.common_tags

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
