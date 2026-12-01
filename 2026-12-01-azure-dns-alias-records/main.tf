# Safe-by-default Azure DNS Alias Records lab.
# All enable_* flags default to false so terraform apply creates ZERO billable resources
# unless you explicitly opt in inside an isolated sandbox subscription.

resource "azurerm_resource_group" "lab" {
  count    = var.enable_dns_zone ? 1 : 0
  name     = var.resource_group_name
  location = var.location

  tags = {
    lab     = "azure-dns-alias-records"
    managed = "terraform"
  }
}

resource "azurerm_dns_zone" "lab" {
  count               = var.enable_dns_zone ? 1 : 0
  name                = var.dns_zone_name
  resource_group_name = azurerm_resource_group.lab[0].name

  tags = {
    lab     = "azure-dns-alias-records"
    managed = "terraform"
  }
}

# Standard SKU Public IP resource (official target type for A/AAAA alias records)
resource "azurerm_public_ip" "lab" {
  count               = var.enable_dns_zone && var.enable_public_ip_alias ? 1 : 0
  name                = "pip-alias-lab-01"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"

  tags = {
    lab     = "azure-dns-alias-records"
    managed = "terraform"
  }
}

# Scenario 1: Alias A record pointing to a Standard SKU Azure Public IP resource
resource "azurerm_dns_a_record" "pip_alias" {
  count               = var.enable_dns_zone && var.enable_public_ip_alias ? 1 : 0
  name                = "web01"
  zone_name           = azurerm_dns_zone.lab[0].name
  resource_group_name = azurerm_resource_group.lab[0].name
  ttl                 = var.record_ttl
  target_resource_id  = azurerm_public_ip.lab[0].id
}

# Scenario 2: Standard A record (server) + same-zone Alias A record (test -> server)
resource "azurerm_dns_a_record" "same_zone_target" {
  count               = var.enable_dns_zone && var.enable_same_zone_alias ? 1 : 0
  name                = "server"
  zone_name           = azurerm_dns_zone.lab[0].name
  resource_group_name = azurerm_resource_group.lab[0].name
  ttl                 = var.record_ttl
  records             = [var.same_zone_target_ip]
}

resource "azurerm_dns_a_record" "same_zone_alias" {
  count               = var.enable_dns_zone && var.enable_same_zone_alias ? 1 : 0
  name                = "test"
  zone_name           = azurerm_dns_zone.lab[0].name
  resource_group_name = azurerm_resource_group.lab[0].name
  ttl                 = var.record_ttl
  target_resource_id  = azurerm_dns_a_record.same_zone_target[0].id
}

# Scenario 3: Zone apex (@) Alias A record pointing to the Standard SKU Public IP
resource "azurerm_dns_a_record" "apex_alias" {
  count               = var.enable_dns_zone && var.enable_public_ip_alias && var.enable_apex_alias ? 1 : 0
  name                = "@"
  zone_name           = azurerm_dns_zone.lab[0].name
  resource_group_name = azurerm_resource_group.lab[0].name
  ttl                 = var.record_ttl
  target_resource_id  = azurerm_public_ip.lab[0].id
}
