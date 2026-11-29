# Safe-by-default Azure ExpressRoute Metro Lab
#
# With default variable values:
#   enable_network           = false
#   enable_metro_circuit     = false
#   enable_metro_direct_port = false
#
# Running `terraform plan` or `terraform apply` with defaults creates ZERO
# billable ExpressRoute circuits, Direct ports, gateways, or public IPs.

resource "azurerm_resource_group" "lab" {
  count    = (var.enable_network || var.enable_metro_circuit || var.enable_metro_direct_port) ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# ---------------------------------------------------------------------------
# Optional: Partner-backed Azure ExpressRoute Metro Circuit (BILLABLE)
# Billing starts as soon as a service key is issued.
# ---------------------------------------------------------------------------
resource "azurerm_express_route_circuit" "metro" {
  count                 = var.enable_metro_circuit ? 1 : 0
  name                  = "er-metro-circuit-lab"
  resource_group_name   = azurerm_resource_group.lab[0].name
  location              = azurerm_resource_group.lab[0].location
  service_provider_name = var.service_provider_name
  peering_location      = var.metro_peering_location
  bandwidth_in_mbps     = var.circuit_bandwidth_in_mbps

  sku {
    tier   = var.sku_tier
    family = var.sku_family
  }

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Optional: ExpressRoute Direct Metro Port Pair (HIGH-COST BILLABLE)
# Requires subscription enrollment (AllowExpressRoutePorts) before creation.
# ---------------------------------------------------------------------------
resource "azurerm_express_route_port" "metro_direct" {
  count               = var.enable_metro_direct_port ? 1 : 0
  name                = "er-direct-metro-port-lab"
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  peering_location    = var.direct_port_peering_location
  bandwidth_in_gbps   = var.direct_port_bandwidth_in_gbps
  encapsulation       = var.direct_port_encapsulation

  link1 {
    admin_enabled = false
  }

  link2 {
    admin_enabled = false
  }

  tags = var.tags
}

# ---------------------------------------------------------------------------
# Optional: VNet + Zone-Redundant ExpressRoute Gateway (BILLABLE)
# ---------------------------------------------------------------------------
resource "azurerm_virtual_network" "lab" {
  count               = var.enable_network ? 1 : 0
  name                = "vnet-er-metro-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "gateway" {
  count                = var.enable_network ? 1 : 0
  name                 = "GatewaySubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = [var.gateway_subnet_prefix]
}

resource "azurerm_public_ip" "er_gw" {
  count               = var.enable_network ? 1 : 0
  name                = "pip-er-gw-metro-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = ["1", "2", "3"]
  tags                = var.tags
}

resource "azurerm_virtual_network_gateway" "er_gw" {
  count               = var.enable_network ? 1 : 0
  name                = "ergw-metro-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  type                = "ExpressRoute"
  sku                 = var.gateway_sku

  ip_configuration {
    name                          = "vnetGatewayConfig"
    public_ip_address_id          = azurerm_public_ip.er_gw[0].id
    private_ip_address_allocation = "Dynamic"
    subnet_id                     = azurerm_subnet.gateway[0].id
  }

  tags = var.tags
}
