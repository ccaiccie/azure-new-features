# Policy-only lab for Azure Firewall IP Groups.
# IMPORTANT: There is intentionally NO azurerm_firewall resource in this configuration.
# Every enable_* flag defaults to false so `terraform apply` creates zero resources
# unless a student explicitly opts in.

resource "azurerm_resource_group" "lab" {
  count    = var.enable_resource_group ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# Pattern A: Inline cidrs directly on azurerm_ip_group.
resource "azurerm_ip_group" "branch_offices" {
  count               = var.enable_resource_group && var.enable_ip_groups ? 1 : 0
  name                = "ipg-branch-offices-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  cidrs               = var.branch_office_cidrs
  tags                = var.tags
}

resource "azurerm_ip_group" "shared_services" {
  count               = var.enable_resource_group && var.enable_ip_groups ? 1 : 0
  name                = "ipg-shared-services-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  cidrs               = var.shared_services_cidrs
  tags                = var.tags
}

# Pattern B: Standalone azurerm_ip_group_cidr resources.
# Per the official Terraform azurerm registry guidance, NEVER set inline `cidrs`
# on the same azurerm_ip_group that uses azurerm_ip_group_cidr resources.
resource "azurerm_ip_group" "partner_ingress" {
  count               = var.enable_resource_group && var.enable_ip_groups ? 1 : 0
  name                = "ipg-partner-ingress-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  tags                = var.tags

  lifecycle {
    ignore_changes = [cidrs]
  }
}

resource "azurerm_ip_group_cidr" "partner_ingress" {
  for_each    = var.enable_resource_group && var.enable_ip_groups ? var.partner_ingress_cidrs : toset([])
  ip_group_id = azurerm_ip_group.partner_ingress[0].id
  cidr        = each.value
}

# Azure Firewall Policy (policy object only; no billable Azure Firewall deployment).
resource "azurerm_firewall_policy" "lab" {
  count               = var.enable_resource_group && var.enable_firewall_policy ? 1 : 0
  name                = var.firewall_policy_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  tags                = var.tags
}

# Rule Collection Group demonstrating IP Groups in Network, Application, and DNAT rules.
resource "azurerm_firewall_policy_rule_collection_group" "lab" {
  count              = var.enable_resource_group && var.enable_ip_groups && var.enable_firewall_policy && var.enable_rule_collection_group ? 1 : 0
  name               = "rcg-ipgroups-demo"
  firewall_policy_id = azurerm_firewall_policy.lab[0].id
  priority           = 500

  network_rule_collection {
    name     = "net-branch-to-shared"
    priority = 400
    action   = "Allow"

    rule {
      name                  = "allow-branch-https-to-shared"
      protocols             = ["TCP"]
      source_ip_groups      = [azurerm_ip_group.branch_offices[0].id]
      destination_ip_groups = [azurerm_ip_group.shared_services[0].id]
      destination_ports     = ["443"]
    }

    rule {
      name                  = "allow-branch-dns-to-shared"
      protocols             = ["UDP", "TCP"]
      source_ip_groups      = [azurerm_ip_group.branch_offices[0].id]
      destination_ip_groups = [azurerm_ip_group.shared_services[0].id]
      destination_ports     = ["53"]
    }
  }

  application_rule_collection {
    name     = "app-branch-egress"
    priority = 500
    action   = "Allow"

    rule {
      name = "allow-branch-to-portal"
      protocols {
        type = "Https"
        port = 443
      }
      source_ip_groups  = [azurerm_ip_group.branch_offices[0].id]
      destination_fqdns = ["portal.example.com"]
    }
  }

  nat_rule_collection {
    name     = "dnat-partner-ingress"
    priority = 300
    action   = "Dnat"

    rule {
      name                = "dnat-partner-to-gateway"
      protocols           = ["TCP"]
      source_ip_groups    = [azurerm_ip_group.partner_ingress[0].id]
      destination_address = "203.0.113.250"
      destination_ports   = ["443"]
      translated_address  = "198.51.100.20"
      translated_port     = "8443"
    }
  }
}
