locals {
  create_net = var.enable_network
  create_cm  = var.enable_network && var.enable_connection_monitor
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_net ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_network_watcher" "lab" {
  count               = local.create_net ? 1 : 0
  name                = var.network_watcher_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
}

resource "azurerm_log_analytics_workspace" "lab" {
  count               = local.create_net ? 1 : 0
  name                = "law-connmon-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku                 = "PerGB2018"
  retention_in_days   = 30
}

resource "azurerm_virtual_network" "lab" {
  count               = local.create_net ? 1 : 0
  name                = "vnet-connmon-lab"
  address_space       = ["10.40.0.0/16"]
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
}

resource "azurerm_subnet" "source" {
  count                = local.create_net ? 1 : 0
  name                 = "snet-source"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = ["10.40.1.0/24"]
}

resource "azurerm_network_security_group" "source" {
  count               = local.create_net ? 1 : 0
  name                = "nsg-connmon-source"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  security_rule {
    name                       = "Allow-Outbound-HTTPS"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = "*"
    destination_address_prefix = "Internet"
  }
}

resource "azurerm_subnet_network_security_group_association" "source" {
  count                     = local.create_net ? 1 : 0
  subnet_id                 = azurerm_subnet.source[0].id
  network_security_group_id = azurerm_network_security_group.source[0].id
}

resource "azurerm_network_interface" "source" {
  count               = local.create_net ? 1 : 0
  name                = "nic-connmon-src"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.source[0].id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_linux_virtual_machine" "source" {
  count               = local.create_net ? 1 : 0
  name                = "vm-connmon-src"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  size                = var.vm_size
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.source[0].id,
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
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}

resource "azurerm_virtual_machine_extension" "nw_agent" {
  count                      = local.create_net ? 1 : 0
  name                       = "NetworkWatcherAgentLinux"
  virtual_machine_id         = azurerm_linux_virtual_machine.source[0].id
  publisher                  = "Microsoft.Azure.NetworkWatcher"
  type                       = "NetworkWatcherAgentLinux"
  type_handler_version       = "1.4"
  auto_upgrade_minor_version = true
}

resource "azurerm_network_connection_monitor" "lab" {
  count              = local.create_cm ? 1 : 0
  name               = "cm-lab-tcp443"
  network_watcher_id = azurerm_network_watcher.lab[0].id
  location           = azurerm_network_watcher.lab[0].location

  endpoint {
    name               = "src-vm-eastus"
    target_resource_id = azurerm_linux_virtual_machine.source[0].id
  }

  endpoint {
    name    = "dst-mslearn"
    address = var.destination_fqdn
  }

  test_configuration {
    name                      = "tc-tcp-443"
    protocol                  = "Tcp"
    test_frequency_in_seconds = var.test_frequency_seconds

    tcp_configuration {
      port                      = 443
      trace_route_enabled       = true
      destination_port_behavior = "ListenIfAvailable"
    }

    success_threshold {
      checks_failed_percent = var.failed_percent_threshold
      round_trip_time_ms    = var.rtt_ms_threshold
    }
  }

  test_group {
    name                     = "tg-vm-to-mslearn"
    source_endpoints         = ["src-vm-eastus"]
    destination_endpoints    = ["dst-mslearn"]
    test_configuration_names = ["tc-tcp-443"]
  }

  output_workspace_resource_ids = [
    azurerm_log_analytics_workspace.lab[0].id,
  ]

  depends_on = [
    azurerm_virtual_machine_extension.nw_agent,
  ]
}

resource "azurerm_monitor_metric_alert" "failed_checks" {
  count               = local.create_cm ? 1 : 0
  name                = "alert-connmon-failed-checks"
  resource_group_name = azurerm_resource_group.lab[0].name
  scopes              = [azurerm_network_connection_monitor.lab[0].id]
  description         = "Alert when Connection Monitor failed check percentage exceeds threshold."
  severity            = 2
  frequency           = "PT5M"
  window_size         = "PT5M"

  criteria {
    metric_namespace = "Microsoft.Network/networkWatchers/connectionMonitors"
    metric_name      = "ChecksFailedPercent"
    aggregation      = "Average"
    operator         = "GreaterThan"
    threshold        = var.failed_percent_threshold
  }
}
