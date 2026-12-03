resource "azurerm_resource_group" "lab" {
  count    = var.enable_network ? 1 : 0
  name     = var.resource_group_name
  location = var.location
}

resource "azurerm_virtual_network" "lab" {
  count               = var.enable_network ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "integration" {
  count                = var.enable_network ? 1 : 0
  name                 = "snet-appservice-integration"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.integration_subnet_prefix]

  delegation {
    name = "app-service-delegation"

    service_delegation {
      name = "Microsoft.Web/serverFarms"
      actions = [
        "Microsoft.Network/virtualNetworks/subnets/action",
      ]
    }
  }
}

resource "azurerm_subnet" "workloads" {
  count                = var.enable_network ? 1 : 0
  name                 = "snet-private-workloads"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.workload_subnet_prefix]
}

resource "azurerm_network_security_group" "integration" {
  count               = var.enable_network ? 1 : 0
  name                = "nsg-appservice-integration"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name

  # Outbound rules apply to traffic routed through VNet integration.
  # Inbound NSG rules do not apply because VNet integration is outbound-only.
  security_rule {
    name                       = "Allow-Outbound-HTTPS"
    priority                   = 100
    direction                  = "Outbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "443"
    source_address_prefix      = var.integration_subnet_prefix
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "integration" {
  count                     = var.enable_network ? 1 : 0
  subnet_id                 = azurerm_subnet.integration[0].id
  network_security_group_id = azurerm_network_security_group.integration[0].id
}

resource "azurerm_service_plan" "lab" {
  count               = (var.enable_network && var.enable_app_service) ? 1 : 0
  name                = "asp-vnet-integration-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  os_type             = "Linux"
  sku_name            = var.app_service_plan_sku
}

resource "azurerm_linux_web_app" "lab" {
  count                     = (var.enable_network && var.enable_app_service) ? 1 : 0
  name                      = var.app_name
  location                  = azurerm_resource_group.lab[0].location
  resource_group_name       = azurerm_resource_group.lab[0].name
  service_plan_id           = azurerm_service_plan.lab[0].id
  virtual_network_subnet_id = azurerm_subnet.integration[0].id

  site_config {
    vnet_route_all_enabled = var.route_all_traffic
  }
}

resource "azurerm_public_ip" "nat" {
  count               = (var.enable_network && var.enable_nat_gateway) ? 1 : 0
  name                = "pip-appservice-nat-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
}

resource "azurerm_nat_gateway" "lab" {
  count                   = (var.enable_network && var.enable_nat_gateway) ? 1 : 0
  name                    = "ngw-appservice-lab"
  location                = azurerm_resource_group.lab[0].location
  resource_group_name     = azurerm_resource_group.lab[0].name
  sku_name                = "Standard"
  idle_timeout_in_minutes = 10
}

resource "azurerm_nat_gateway_public_ip_association" "lab" {
  count                = (var.enable_network && var.enable_nat_gateway) ? 1 : 0
  nat_gateway_id       = azurerm_nat_gateway.lab[0].id
  public_ip_address_id = azurerm_public_ip.nat[0].id
}

resource "azurerm_subnet_nat_gateway_association" "integration" {
  count          = (var.enable_network && var.enable_nat_gateway) ? 1 : 0
  subnet_id      = azurerm_subnet.integration[0].id
  nat_gateway_id = azurerm_nat_gateway.lab[0].id
}
