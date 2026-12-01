# ------------------------------------------------------------------------------
# Base Private Network Skeleton (No billable Load Balancers, NAT Gateways, or Public IPs)
# ------------------------------------------------------------------------------

resource "azurerm_resource_group" "lab" {
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_virtual_network" "lab" {
  name                = "vnet-lb-nat-lab"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  address_space       = var.vnet_address_space
  tags                = var.tags
}

# Private subnets disable implicit default outbound access explicitly.
resource "azurerm_subnet" "nva" {
  name                            = "snet-nva-internal"
  resource_group_name             = azurerm_resource_group.lab.name
  virtual_network_name            = azurerm_virtual_network.lab.name
  address_prefixes                = [var.nva_subnet_prefix]
  default_outbound_access_enabled = false
}

resource "azurerm_subnet" "workload" {
  name                            = "snet-workload-private"
  resource_group_name             = azurerm_resource_group.lab.name
  virtual_network_name            = azurerm_virtual_network.lab.name
  address_prefixes                = [var.workload_subnet_prefix]
  default_outbound_access_enabled = false
}

# ------------------------------------------------------------------------------
# Optional Billable Component 1: Internal Standard Load Balancer + HA Ports Rule
# Gated by var.enable_load_balancer (default = false)
# ------------------------------------------------------------------------------

resource "azurerm_lb" "internal_nva" {
  count               = var.enable_load_balancer ? 1 : 0
  name                = "lbi-nva-haports-lab"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                          = "fe-nva-internal"
    subnet_id                     = azurerm_subnet.nva.id
    private_ip_address_allocation = "Static"
    private_ip_address            = var.lb_private_ip_address
    zones                         = ["1", "2", "3"]
  }
}

resource "azurerm_lb_backend_address_pool" "nva" {
  count           = var.enable_load_balancer ? 1 : 0
  loadbalancer_id = azurerm_lb.internal_nva[0].id
  name            = "bep-nva-pool"
}

resource "azurerm_lb_probe" "nva_health" {
  count               = var.enable_load_balancer ? 1 : 0
  loadbalancer_id     = azurerm_lb.internal_nva[0].id
  name                = "hp-nva-tcp"
  protocol            = "Tcp"
  port                = var.lb_probe_port
  interval_in_seconds = 5
  number_of_probes    = 2
}

# HA Ports rule: frontend_port = 0, backend_port = 0, protocol = "All"
# Balances all TCP and UDP flows simultaneously for active-active NVAs.
resource "azurerm_lb_rule" "ha_ports" {
  count                          = var.enable_load_balancer ? 1 : 0
  loadbalancer_id                = azurerm_lb.internal_nva[0].id
  name                           = "lbr-nva-ha-ports"
  protocol                       = "All"
  frontend_port                  = 0
  backend_port                   = 0
  frontend_ip_configuration_name = "fe-nva-internal"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.nva[0].id]
  probe_id                       = azurerm_lb_probe.nva_health[0].id
  floating_ip_enabled            = false
  tcp_reset_enabled              = true
  idle_timeout_in_minutes        = 4
  load_distribution              = "Default"
}

# ------------------------------------------------------------------------------
# Optional Billable Component 2: Azure NAT Gateway + Public IP Prefix + Subnet
# Gated by var.enable_nat_gateway (default = false)
# ------------------------------------------------------------------------------

resource "azurerm_public_ip_prefix" "nat" {
  count               = var.enable_nat_gateway ? 1 : 0
  name                = "ippre-nat-outbound-lab"
  location            = azurerm_resource_group.lab.location
  resource_group_name = azurerm_resource_group.lab.name
  prefix_length       = var.public_ip_prefix_length
  sku                 = var.nat_gateway_sku_name
  zones               = var.nat_gateway_sku_name == "Standard" ? [var.nat_gateway_zone] : ["1", "2", "3"]
  tags                = var.tags
}

resource "azurerm_nat_gateway" "outbound" {
  count                   = var.enable_nat_gateway ? 1 : 0
  name                    = "ng-workload-outbound-lab"
  location                = azurerm_resource_group.lab.location
  resource_group_name     = azurerm_resource_group.lab.name
  sku_name                = var.nat_gateway_sku_name
  idle_timeout_in_minutes = var.nat_gateway_idle_timeout_minutes
  # StandardV2 is zone-redundant by default and zones must be omitted.
  zones = var.nat_gateway_sku_name == "Standard" ? [var.nat_gateway_zone] : null
  tags  = var.tags
}

resource "azurerm_nat_gateway_public_ip_prefix_association" "outbound" {
  count               = var.enable_nat_gateway ? 1 : 0
  nat_gateway_id      = azurerm_nat_gateway.outbound[0].id
  public_ip_prefix_id = azurerm_public_ip_prefix.nat[0].id
}

resource "azurerm_subnet_nat_gateway_association" "workload" {
  count          = var.enable_nat_gateway ? 1 : 0
  subnet_id      = azurerm_subnet.workload.id
  nat_gateway_id = azurerm_nat_gateway.outbound[0].id
}
