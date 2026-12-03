locals {
  create_vnet        = var.enable_vnet
  create_nat_gateway = var.enable_vnet && var.enable_nat_gateway
  create_udr         = var.enable_vnet && var.enable_udr
  create_aks         = var.enable_vnet && var.enable_aks_overlay

  common_tags = {
    lab     = "2026-12-03-azure-aks-cni-overlay"
    managed = "terraform"
  }
}

resource "azurerm_resource_group" "this" {
  count    = local.create_vnet ? 1 : 0
  name     = "rg-${var.name_prefix}"
  location = var.location
  tags     = local.common_tags
}

resource "azurerm_virtual_network" "this" {
  count               = local.create_vnet ? 1 : 0
  name                = "vnet-${var.name_prefix}"
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  address_space       = [var.vnet_cidr]
  tags                = local.common_tags
}

resource "azurerm_subnet" "nodes" {
  count                = local.create_vnet ? 1 : 0
  name                 = "snet-aks-nodes"
  resource_group_name  = azurerm_resource_group.this[0].name
  virtual_network_name = azurerm_virtual_network.this[0].name
  address_prefixes     = [var.node_subnet_cidr]
}

resource "azurerm_subnet" "pool2" {
  count                = local.create_vnet ? 1 : 0
  name                 = "snet-aks-pool2"
  resource_group_name  = azurerm_resource_group.this[0].name
  virtual_network_name = azurerm_virtual_network.this[0].name
  address_prefixes     = [var.secondary_pool_subnet_cidr]
}

# Optional Path A: User-Assigned NAT Gateway for BYO VNet egress
resource "azurerm_public_ip" "nat" {
  count               = local.create_nat_gateway ? 1 : 0
  name                = "pip-nat-${var.name_prefix}"
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = local.common_tags
}

resource "azurerm_nat_gateway" "this" {
  count               = local.create_nat_gateway ? 1 : 0
  name                = "natgw-${var.name_prefix}"
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  sku_name            = "Standard"
  tags                = local.common_tags
}

resource "azurerm_nat_gateway_public_ip_association" "this" {
  count                = local.create_nat_gateway ? 1 : 0
  nat_gateway_id       = azurerm_nat_gateway.this[0].id
  public_ip_address_id = azurerm_public_ip.nat[0].id
}

resource "azurerm_subnet_nat_gateway_association" "nodes" {
  count          = local.create_nat_gateway ? 1 : 0
  subnet_id      = azurerm_subnet.nodes[0].id
  nat_gateway_id = azurerm_nat_gateway.this[0].id
}

# Optional Path B: User-Defined Routing (UDR) to Firewall / NVA
resource "azurerm_route_table" "egress" {
  count               = local.create_udr ? 1 : 0
  name                = "rt-${var.name_prefix}-egress"
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  tags                = local.common_tags

  route {
    name                   = "default-to-nva"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = var.nva_private_ip
  }
}

resource "azurerm_subnet_route_table_association" "nodes" {
  count          = local.create_udr ? 1 : 0
  subnet_id      = azurerm_subnet.nodes[0].id
  route_table_id = azurerm_route_table.egress[0].id
}

# Optional Azure CNI Overlay AKS Cluster (explicit plugin + mode per official docs)
resource "azurerm_kubernetes_cluster" "overlay" {
  count               = local.create_aks ? 1 : 0
  name                = "aks-${var.name_prefix}"
  location            = azurerm_resource_group.this[0].location
  resource_group_name = azurerm_resource_group.this[0].name
  dns_prefix          = var.name_prefix
  tags                = local.common_tags

  default_node_pool {
    name           = "system"
    node_count     = var.node_count
    vm_size        = var.node_vm_size
    vnet_subnet_id = azurerm_subnet.nodes[0].id
    max_pods       = var.max_pods_per_node
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    pod_cidr            = var.pod_cidr
    service_cidr        = var.service_cidr
    dns_service_ip      = var.dns_service_ip
    load_balancer_sku   = "standard"
    outbound_type       = var.outbound_type
  }
}
