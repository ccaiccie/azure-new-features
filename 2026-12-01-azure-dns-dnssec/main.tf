locals {
  create_rg          = var.enable_resource_group
  create_parent_zone = var.enable_resource_group && var.enable_parent_dns_zone
  create_child_zone  = local.create_parent_zone && var.enable_child_dns_zone
  create_sample_a    = local.create_parent_zone && var.enable_sample_a_record
  child_zone_fqdn    = "${var.child_zone_label}.${var.parent_zone_name}"
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_dns_zone" "parent" {
  count               = local.create_parent_zone ? 1 : 0
  name                = var.parent_zone_name
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

resource "azurerm_dns_a_record" "sample" {
  count               = local.create_sample_a ? 1 : 0
  name                = var.sample_record_name
  zone_name           = azurerm_dns_zone.parent[0].name
  resource_group_name = azurerm_resource_group.lab[0].name
  ttl                 = 3600
  records             = [var.sample_record_ipv4]
}

resource "azurerm_dns_zone" "child" {
  count               = local.create_child_zone ? 1 : 0
  name                = local.child_zone_fqdn
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags
}

# Delegates the optional child zone from the parent Azure Public DNS zone.
# DNSSEC signing (az network dns dnssec-config create) and DS record publication
# are performed via cli-walkthrough.sh so operators explicitly control DS ordering.
resource "azurerm_dns_ns_record" "child_delegation" {
  count               = local.create_child_zone ? 1 : 0
  name                = var.child_zone_label
  zone_name           = azurerm_dns_zone.parent[0].name
  resource_group_name = azurerm_resource_group.lab[0].name
  ttl                 = 3600
  records             = azurerm_dns_zone.child[0].name_servers
}
