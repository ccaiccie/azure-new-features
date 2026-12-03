# Safe-by-default Azure ExpressRoute Route Filter lab.
# All enable_* flags default to false so terraform apply creates zero resources.
# This configuration intentionally does NOT create an ExpressRoute circuit,
# Microsoft peering, or public IP prefix.

resource "azurerm_resource_group" "lab" {
  count    = var.enable_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

resource "azurerm_route_filter" "this" {
  count               = var.enable_resource_group && var.enable_route_filter ? 1 : 0
  name                = var.route_filter_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  tags                = var.tags

  # Per official Microsoft Learn docs:
  # A route filter can have only one rule, which must be of type Allow,
  # containing a list of BGP community values.
  rule {
    name        = var.rule_name
    access      = "Allow"
    rule_type   = "Community"
    communities = var.bgp_communities
  }
}
