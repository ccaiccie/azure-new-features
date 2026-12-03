locals {
  create_network        = var.enable_base_network
  create_pool           = var.enable_base_network && var.enable_shared_capacity_pool
  create_extra_consumer = local.create_pool && var.enable_extra_consumer
  create_udrs           = local.create_pool && var.enable_sample_udrs

  # Supported from API version 2026-03-01 per official Microsoft Learn docs.
  vna_api_type = "Microsoft.Network/virtualNetworkAppliances@2026-03-01"
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_network ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# -----------------------------------------------------------------------------
# Provider VNet + dedicated VirtualNetworkApplianceSubnet
# -----------------------------------------------------------------------------
resource "azurerm_virtual_network" "provider" {
  count               = local.create_network ? 1 : 0
  name                = var.provider_vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.10.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "provider_appliance" {
  count                = local.create_network ? 1 : 0
  name                 = "VirtualNetworkApplianceSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.provider[0].name
  address_prefixes     = ["10.10.0.0/24"]
}

resource "azurerm_subnet" "provider_workload" {
  count                = local.create_network ? 1 : 0
  name                 = "workload-subnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.provider[0].name
  address_prefixes     = ["10.10.1.0/24"]
}

# -----------------------------------------------------------------------------
# Consumer 1 VNet + dedicated VirtualNetworkApplianceSubnet
# -----------------------------------------------------------------------------
resource "azurerm_virtual_network" "consumer" {
  count               = local.create_network ? 1 : 0
  name                = var.consumer_vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.20.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "consumer_appliance" {
  count                = local.create_network ? 1 : 0
  name                 = "VirtualNetworkApplianceSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.consumer[0].name
  address_prefixes     = ["10.20.0.0/24"]
}

resource "azurerm_subnet" "consumer_workload" {
  count                = local.create_network ? 1 : 0
  name                 = "workload-subnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.consumer[0].name
  address_prefixes     = ["10.20.1.0/24"]
}

# -----------------------------------------------------------------------------
# Optional Consumer 2 VNet (only when enable_extra_consumer = true)
# -----------------------------------------------------------------------------
resource "azurerm_virtual_network" "extra_consumer" {
  count               = local.create_extra_consumer ? 1 : 0
  name                = var.extra_consumer_vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = ["10.30.0.0/16"]
  tags                = var.tags
}

resource "azurerm_subnet" "extra_consumer_appliance" {
  count                = local.create_extra_consumer ? 1 : 0
  name                 = "VirtualNetworkApplianceSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.extra_consumer[0].name
  address_prefixes     = ["10.30.0.0/24"]
}

# -----------------------------------------------------------------------------
# Shared Capacity Provider (AzAPI — AzureRM does not support VNA currently)
# Official rule: Shared capacity supports ONLY the 200-Gbps provider tier.
# -----------------------------------------------------------------------------
resource "azapi_resource" "provider_vna" {
  count     = local.create_pool ? 1 : 0
  type      = local.vna_api_type
  name      = var.provider_appliance_name
  parent_id = azurerm_resource_group.lab[0].id
  location  = azurerm_resource_group.lab[0].location
  tags      = var.tags

  body = {
    properties = {
      bandwidthInGbps = 200
      subnet = {
        id = azurerm_subnet.provider_appliance[0].id
      }
    }
  }

  response_export_values = ["properties.ipConfigurations"]
}

# -----------------------------------------------------------------------------
# Shared Capacity Consumer 1 (AzAPI)
# Official rule: bandwidthInGbps = 0 selects shared capacity (does NOT disable
# forwarding) and references the provider's full Azure resource ID.
# Provider association is capacity sharing only, NOT a data-plane hop.
# -----------------------------------------------------------------------------
resource "azapi_resource" "consumer_vna" {
  count     = local.create_pool ? 1 : 0
  type      = local.vna_api_type
  name      = var.consumer_appliance_name
  parent_id = azurerm_resource_group.lab[0].id
  location  = azurerm_resource_group.lab[0].location
  tags      = var.tags

  body = {
    properties = {
      bandwidthInGbps = 0
      capacityProvider = {
        id = azapi_resource.provider_vna[0].id
      }
      subnet = {
        id = azurerm_subnet.consumer_appliance[0].id
      }
    }
  }

  response_export_values = ["properties.ipConfigurations"]

  # Wait until provider provisioning succeeds; on destroy, Terraform deletes
  # consumers before the provider because of this dependency.
  depends_on = [azapi_resource.provider_vna]
}

# -----------------------------------------------------------------------------
# Optional Shared Capacity Consumer 2 (requires quota > 2 appliances/region)
# -----------------------------------------------------------------------------
resource "azapi_resource" "extra_consumer_vna" {
  count     = local.create_extra_consumer ? 1 : 0
  type      = local.vna_api_type
  name      = var.extra_consumer_appliance_name
  parent_id = azurerm_resource_group.lab[0].id
  location  = azurerm_resource_group.lab[0].location
  tags      = var.tags

  body = {
    properties = {
      bandwidthInGbps = 0
      capacityProvider = {
        id = azapi_resource.provider_vna[0].id
      }
      subnet = {
        id = azurerm_subnet.extra_consumer_appliance[0].id
      }
    }
  }

  response_export_values = ["properties.ipConfigurations"]

  depends_on = [azapi_resource.provider_vna]
}

# -----------------------------------------------------------------------------
# Optional Sample UDRs (routing is separate from capacity association)
# Each VNet routes east-west traffic to its OWN appliance's private IP.
# -----------------------------------------------------------------------------
resource "azurerm_route_table" "consumer_spoke_rt" {
  count               = local.create_udrs ? 1 : 0
  name                = "rt-consumer-workload"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags

  route {
    name                   = "east-west-via-consumer-vna"
    address_prefix         = "10.0.0.0/8"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = try(azapi_resource.consumer_vna[0].output.properties.ipConfigurations[0].properties.privateIPAddress, "10.20.0.4")
  }
}

resource "azurerm_subnet_route_table_association" "consumer_workload_rt" {
  count          = local.create_udrs ? 1 : 0
  subnet_id      = azurerm_subnet.consumer_workload[0].id
  route_table_id = azurerm_route_table.consumer_spoke_rt[0].id
}
