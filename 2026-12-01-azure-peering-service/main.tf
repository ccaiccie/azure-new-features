# Safe-by-default Azure Peering Service lab.
# All enable_* flags default to false so `terraform apply` creates ZERO resources
# unless the student explicitly opts in.
#
# Note: The HashiCorp `azurerm` provider does not currently expose a native
# `azurerm_peering_service` resource. This lab uses `azurerm_resource_group`
# alongside the official Microsoft `Azure/azapi` provider targeting the
# documented ARM resource types:
#   - Microsoft.Peering/peeringServices@2025-05-01
#   - Microsoft.Peering/peeringServices/prefixes@2025-05-01
#
# Subscription feature registration (`AllowPeeringService`) and provider
# registration (`Microsoft.Peering`) are handled in cli-walkthrough.sh (EXECUTE=0).

locals {
  create_rg             = var.enable_resource_group
  create_peering        = var.enable_resource_group && var.enable_peering_service
  create_peering_prefix = var.enable_resource_group && var.enable_peering_service && var.enable_peering_service_prefix

  peering_service_properties = merge(
    {
      peeringServiceLocation         = var.peering_service_location
      peeringServiceProvider         = var.peering_service_provider
      providerPrimaryPeeringLocation = var.provider_primary_peering_location
    },
    var.provider_backup_peering_location != "" ? {
      providerBackupPeeringLocation = var.provider_backup_peering_location
    } : {}
  )
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azapi_resource" "peering_service" {
  count     = local.create_peering ? 1 : 0
  type      = "Microsoft.Peering/peeringServices@2025-05-01"
  name      = var.peering_service_name
  location  = var.location
  parent_id = azurerm_resource_group.lab[0].id
  tags      = var.tags

  body = {
    properties = local.peering_service_properties
  }
}

resource "azapi_resource" "peering_service_prefix" {
  count     = local.create_peering_prefix ? 1 : 0
  type      = "Microsoft.Peering/peeringServices/prefixes@2025-05-01"
  name      = var.prefix_resource_name
  parent_id = azapi_resource.peering_service[0].id

  body = {
    properties = {
      prefix                  = var.public_ipv4_prefix
      peeringServicePrefixKey = var.peering_service_prefix_key
    }
  }
}
