locals {
  create_rg         = var.enable_resource_group
  create_parent     = local.create_rg && var.enable_parent_policy
  create_child      = local.create_parent && var.enable_child_policy
  create_parent_rcg = local.create_parent && var.enable_parent_rule_collection_group
  create_child_rcg  = local.create_child && var.enable_child_rule_collection_group
  create_firewall   = local.create_child && var.enable_firewall_instance
}

resource "azurerm_resource_group" "lab" {
  count    = local.create_rg ? 1 : 0
  name     = var.resource_group_name
  location = var.location
  tags     = var.tags
}

# ---------------------------------------------------------------------------
# 1. Parent (Base) Azure Firewall Policy — owned by the Security Team
# ---------------------------------------------------------------------------
resource "azurerm_firewall_policy" "parent" {
  count               = local.create_parent ? 1 : 0
  name                = var.parent_policy_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_resource_group.lab[0].location
  sku                 = var.policy_sku

  threat_intelligence_mode = var.parent_threat_intel_mode

  threat_intelligence_allowlist {
    ip_addresses = var.parent_ti_allowlist_ips
  }

  tags = merge(var.tags, {
    role = "parent-base-policy"
  })
}

# Parent rule collection group: org-mandated guardrails inherited by all children.
# Inherited network rule collections are always prioritized over child network
# rule collections; inherited application rule collections are always prioritized
# over child application rule collections.
resource "azurerm_firewall_policy_rule_collection_group" "parent" {
  count              = local.create_parent_rcg ? 1 : 0
  name               = "rcg-base-security-guardrails"
  firewall_policy_id = azurerm_firewall_policy.parent[0].id
  priority           = 200

  network_rule_collection {
    name     = "nrc-org-deny-icmp-and-legacy"
    priority = 210
    action   = "Deny"

    rule {
      name                  = "deny-icmp-everywhere"
      protocols             = ["ICMP"]
      source_addresses      = ["*"]
      destination_addresses = ["*"]
      destination_ports     = ["*"]
    }

    rule {
      name                  = "deny-telnet-outbound"
      protocols             = ["TCP"]
      source_addresses      = ["*"]
      destination_addresses = ["*"]
      destination_ports     = ["23"]
    }
  }

  application_rule_collection {
    name     = "arc-org-allow-core-microsoft"
    priority = 310
    action   = "Allow"

    rule {
      name = "allow-microsoft-learn"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses  = ["192.0.2.0/24"]
      destination_fqdns = ["learn.microsoft.com"]
    }
  }
}

# ---------------------------------------------------------------------------
# 2. Child Azure Firewall Policy — owned by an Application Team (e.g. Sales)
#    Must reside in the SAME region as the parent policy.
# ---------------------------------------------------------------------------
resource "azurerm_firewall_policy" "child" {
  count               = local.create_child ? 1 : 0
  name                = var.child_policy_name
  resource_group_name = azurerm_resource_group.lab[0].name
  location            = azurerm_firewall_policy.parent[0].location
  sku                 = var.policy_sku

  # Official parent-policy inheritance link
  base_policy_id = azurerm_firewall_policy.parent[0].id

  # Official rule: child may only override Threat Intelligence with a stricter mode
  # (for example, parent Alert -> child Deny; child cannot disable or weaken).
  threat_intelligence_mode = var.child_threat_intel_mode

  # Official rule: allowlist is inherited from parent; child appends additional IPs.
  threat_intelligence_allowlist {
    ip_addresses = var.child_ti_allowlist_ips
  }

  tags = merge(var.tags, {
    role = "child-app-policy"
  })
}

# Child rule collection group:
# - Child network and application collections run AFTER inherited collections of the same type.
# - DNAT (NAT) rule collections are NOT inherited from parent, so they must be defined here.
resource "azurerm_firewall_policy_rule_collection_group" "child" {
  count              = local.create_child_rcg ? 1 : 0
  name               = "rcg-child-salesapp-rules"
  firewall_policy_id = azurerm_firewall_policy.child[0].id
  priority           = 500

  # Child-only DNAT collection (NAT rules are never inherited from the parent policy)
  nat_rule_collection {
    name     = "dnat-salesapp-inbound-web"
    priority = 110
    action   = "Dnat"

    rule {
      name                = "dnat-https-to-sales-frontend"
      protocols           = ["TCP"]
      source_addresses    = ["198.51.100.0/24"]
      destination_address = var.child_dnat_public_ip
      destination_ports   = ["443"]
      translated_address  = var.child_dnat_translated_ip
      translated_port     = 8443
    }
  }

  network_rule_collection {
    name     = "nrc-salesapp-allow-https"
    priority = 220
    action   = "Allow"

    rule {
      name                  = "allow-sales-api-egress"
      protocols             = ["TCP"]
      source_addresses      = ["192.0.2.0/24"]
      destination_addresses = ["203.0.113.0/24"]
      destination_ports     = ["443"]
    }
  }

  application_rule_collection {
    name     = "arc-salesapp-allow-endpoints"
    priority = 320
    action   = "Allow"

    rule {
      name = "allow-sales-partner-fqdn"
      protocols {
        type = "Https"
        port = 443
      }
      source_addresses  = ["192.0.2.0/24"]
      destination_fqdns = ["api.contoso.example"]
    }
  }
}

# ---------------------------------------------------------------------------
# 3. Optional Billable Azure Firewall Instance (OFF by default)
#    An Azure Firewall instance bills by the hour. Leave enable_firewall_instance = false
#    unless you intentionally opt in and plan to destroy promptly.
# ---------------------------------------------------------------------------
resource "azurerm_virtual_network" "fw" {
  count               = local.create_firewall ? 1 : 0
  name                = "vnet-azfw-hierarchy-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  address_space       = var.firewall_vnet_address_space
  tags                = var.tags
}

resource "azurerm_subnet" "fw" {
  count                = local.create_firewall ? 1 : 0
  name                 = "AzureFirewallSubnet"
  resource_group_name  = azurerm_resource_group.lab[0].name
  virtual_network_name = azurerm_virtual_network.fw[0].name
  address_prefixes     = [var.firewall_subnet_prefix]
}

resource "azurerm_public_ip" "fw" {
  count               = local.create_firewall ? 1 : 0
  name                = "pip-azfw-hierarchy-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_firewall" "sales" {
  count               = local.create_firewall ? 1 : 0
  name                = "afw-salesapp-lab"
  location            = azurerm_resource_group.lab[0].location
  resource_group_name = azurerm_resource_group.lab[0].name
  sku_name            = "AZFW_VNet"
  sku_tier            = var.policy_sku

  # Official rule: an Azure Firewall can have only ONE assigned policy.
  # Assign the child policy so this firewall receives both parent + child rules.
  firewall_policy_id = azurerm_firewall_policy.child[0].id

  ip_configuration {
    name                 = "fw-ipconfig"
    subnet_id            = azurerm_subnet.fw[0].id
    public_ip_address_id = azurerm_public_ip.fw[0].id
  }

  tags = var.tags
}
