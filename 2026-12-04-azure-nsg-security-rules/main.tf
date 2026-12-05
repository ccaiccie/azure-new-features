# Safe-by-default Azure Network Security Group (NSG) lab.
# Every enable_* flag defaults to false so `terraform apply` creates zero resources
# unless a student explicitly opts in.

resource "azurerm_resource_group" "lab" {
  count    = var.enable_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location

  tags = {
    environment = "lab"
    owner       = "example.com"
    topic       = "azure-nsg-security-rules"
  }
}

resource "azurerm_virtual_network" "lab" {
  count               = var.enable_resource_group && var.enable_network ? 1 : 0
  name                = var.vnet_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.vnet_address_space
}

resource "azurerm_subnet" "app" {
  count                = var.enable_resource_group && var.enable_network ? 1 : 0
  name                 = var.subnet_name
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.lab[0].name
  address_prefixes     = var.subnet_address_prefixes
}

resource "azurerm_network_security_group" "app" {
  count               = var.enable_resource_group && var.enable_nsg ? 1 : 0
  name                = var.nsg_name
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
}

# Rule 1 (Priority 100): Augmented inbound rule allowing HTTPS (443) and alternate HTTPS (8443)
# from multiple documentation-range source prefixes in a single rule.
resource "azurerm_network_security_rule" "allow_https_inbound" {
  count                       = var.enable_resource_group && var.enable_nsg && var.enable_nsg_rules ? 1 : 0
  name                        = "AllowHttpsFromTrustedCidrs"
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_ranges     = ["443", "8443"]
  source_address_prefixes     = var.allowed_https_source_prefixes
  destination_address_prefix  = var.subnet_address_prefixes[0]
  resource_group_name         = azurerm_resource_group.lab[0].name
  network_security_group_name = azurerm_network_security_group.app[0].name
}

# Rule 2 (Priority 110): Restricted management rule using a validated non-wildcard source CIDR.
# In production, prefer Azure Bastion instead of exposing SSH or RDP on public IPs.
resource "azurerm_network_security_rule" "allow_admin_from_trusted_cidr" {
  count                       = var.enable_resource_group && var.enable_nsg && var.enable_nsg_rules ? 1 : 0
  name                        = "AllowAdminFromTrustedCidr"
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = var.admin_destination_port
  source_address_prefix       = var.admin_source_address_prefix
  destination_address_prefix  = var.subnet_address_prefixes[0]
  resource_group_name         = azurerm_resource_group.lab[0].name
  network_security_group_name = azurerm_network_security_group.app[0].name
}

# Rule 3 (Priority 200): Outbound rule using a regional Azure Service Tag (e.g., Storage.EastUS2).
resource "azurerm_network_security_rule" "allow_storage_outbound" {
  count                       = var.enable_resource_group && var.enable_nsg && var.enable_nsg_rules ? 1 : 0
  name                        = "AllowRegionalStorageOutbound"
  priority                    = 200
  direction                   = "Outbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = var.subnet_address_prefixes[0]
  destination_address_prefix  = var.storage_service_tag
  resource_group_name         = azurerm_resource_group.lab[0].name
  network_security_group_name = azurerm_network_security_group.app[0].name
}

# Rule 4 (Priority 4096): Explicit outbound deny overriding the default AllowInternetOutBound (65001)
# rule so only explicitly allowed outbound destinations (such as Storage.EastUS2 at priority 200) pass.
resource "azurerm_network_security_rule" "deny_internet_outbound" {
  count                       = var.enable_resource_group && var.enable_nsg && var.enable_nsg_rules ? 1 : 0
  name                        = "DenyInternetOutboundOverride"
  priority                    = 4096
  direction                   = "Outbound"
  access                      = "Deny"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "*"
  destination_address_prefix  = "Internet"
  resource_group_name         = azurerm_resource_group.lab[0].name
  network_security_group_name = azurerm_network_security_group.app[0].name
}

resource "azurerm_subnet_network_security_group_association" "app" {
  count                     = var.enable_resource_group && var.enable_network && var.enable_nsg && var.enable_subnet_association ? 1 : 0
  subnet_id                 = azurerm_subnet.app[0].id
  network_security_group_id = azurerm_network_security_group.app[0].id
}

# Optional reference only: inspecting Service Tag prefixes via the official azurerm data source.
# Left commented out so offline validation and safe defaults never query a live subscription.
#
# data "azurerm_network_service_tags" "storage_example" {
#   location        = var.location
#   service         = "Storage"
#   location_filter = var.location
# }
