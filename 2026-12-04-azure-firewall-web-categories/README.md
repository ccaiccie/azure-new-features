# Azure Firewall Web Categories: Standard vs Premium Safe Lab

Safe-by-default Terraform and Azure CLI lab for **Azure Firewall web categories**, demonstrating:

- An **Azure Firewall Premium** firewall policy (`azurerm_firewall_policy` with `sku = "Premium"`) so the policy SKU matches a Premium firewall instance.
- A **Rule Collection Group** (`azurerm_firewall_policy_rule_collection_group`) implementing Microsoft's official category exception pattern:
  - **Priority 100 (`Allow`)**: `www.linkedin.com` via `destination_fqdns`
  - **Priority 200 (`Deny`)**: `SocialNetworking` via `web_categories`
- Optional **Log Analytics workspace** and **`AZFWApplicationRule`** diagnostic setting for querying web category logs.
- Optional **Azure Firewall Premium** instance (disabled by default).

## Cost and Safety Notice

**All `enable_*` flags default to `false`.** Running `terraform apply` out of the box creates **zero Azure resources** and incurs **zero cost**.

- An Azure Firewall instance bills by the **deployment hour** plus **data processed** (per GB), with optional Capacity Units for prescaling. Keep `enable_firewall_instance = false` unless you are actively testing and plan to run `terraform destroy` immediately afterward.
- Prices vary by Azure region. Verify current Standard and Premium pricing on the official Azure Firewall pricing page before deploying any billable resource:
  - https://azure.microsoft.com/en-us/pricing/details/azure-firewall/

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/azurerm` provider version constraints |
| `variables.tf` | Input variables and opt-in `enable_*` flags (all default `false`) |
| `main.tf` | Firewall Policy, Rule Collection Group (`priority 100` Allow + `priority 200` Deny), and optional Log Analytics / Firewall resources |
| `outputs.tf` | Safe `try(..., null)` outputs for optional resources |
| `terraform.tfvars.example` | Copy to `terraform.tfvars` to opt in selectively |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) Azure CLI walkthrough |

## Quick Start (Offline Validation — Zero Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Dry-Run Azure CLI Walkthrough

```bash
chmod +x cli-walkthrough.sh
./cli-walkthrough.sh
```

`EXECUTE` defaults to `0`, so the script only prints the commands. Set `EXECUTE=1` only after signing in to your own test subscription and confirming you want to create resources.

## Sample KQL Query (`AZFWApplicationRule`)

Once an Azure Firewall sends Application logs to Log Analytics (`AZFWApplicationRule` table), filter for explicitly matched web category events:

```kql
AZFWApplicationRule
| where TimeGenerated > ago(1h)
| where isnotempty(WebCategory)
| project TimeGenerated, SourceIp, Protocol, Fqdn, TargetUrl, IsTlsInspected, WebCategory, Action, RuleCollection, Rule
| order by TimeGenerated desc
```

> **Note from official docs:** The `WebCategory` field is populated only when the web category is explicitly configured in a firewall policy application rule. If no rule explicitly matches a site (for example, `www.bing.com` with no Search Engines rule), Azure Firewall logs a default deny (`ActionReason == "Default Action"`) without a web category.

## Key Official Rules Covered

1. **SKU support:** Web categories are available in **Standard** (FQDN-only) and **Premium** (full URL for HTTP and TLS-inspected HTTPS). **Basic** does not support web categories.
2. **Policy-only and SKU match:** Premium web categories require a Firewall Policy, and the policy SKU must match the firewall SKU.
3. **Rule processing order:** Parent policy before child policy; rule collection groups and rule collections by ascending priority (`100`–`65000`); rule types always in order **DNAT → Network → Application**.
4. **Web Category Check & change requests:** Under Firewall Policy Settings, Web Category Check requires `Microsoft.Network/azureWebCategories/*` at the subscription level. Category change requests return a tracking token.
5. **No TLS termination categories:** `Education`, `Finance`, `Government`, and `Health and medicine` do not support TLS termination for privacy and compliance reasons. Add specific URLs manually to application rules (for example, `www.princeton.edu`) when needed.

## Official References

- Azure Firewall web categories: https://learn.microsoft.com/en-us/azure/firewall/web-categories
- Azure Firewall Premium features: https://learn.microsoft.com/en-us/azure/firewall/premium-features
- Azure Firewall features by SKU: https://learn.microsoft.com/en-us/azure/firewall/features-by-sku
- Choose the right Azure Firewall SKU: https://learn.microsoft.com/en-us/azure/firewall/choose-firewall-sku
- Azure Firewall rule processing logic: https://learn.microsoft.com/en-us/azure/firewall/rule-processing
- Azure Firewall policy rule sets: https://learn.microsoft.com/en-us/azure/firewall/policy-rule-sets
- Azure Firewall Premium certificates: https://learn.microsoft.com/en-us/azure/firewall/premium-certificates
- Deploy and configure Azure Firewall Premium: https://learn.microsoft.com/en-us/azure/firewall/premium-deploy
- Monitor Azure Firewall logs and metrics: https://learn.microsoft.com/en-us/azure/firewall/monitor-firewall
- Azure Firewall monitoring data reference: https://learn.microsoft.com/en-us/azure/firewall/monitor-firewall-reference
- Azure Firewall FAQ: https://learn.microsoft.com/en-us/azure/firewall/firewall-faq
- Deploy Azure Firewall using Terraform: https://learn.microsoft.com/en-us/azure/firewall/deploy-terraform
- ARM template reference (`Microsoft.Network/firewallPolicies`): https://learn.microsoft.com/en-us/azure/templates/microsoft.network/firewallpolicies
- Azure Monitor table `AZFWApplicationRule`: https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/azfwapplicationrule
- Azure Firewall pricing: https://azure.microsoft.com/en-us/pricing/details/azure-firewall/
- Terraform `azurerm_firewall_policy`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy
- Terraform `azurerm_firewall_policy_rule_collection_group`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy_rule_collection_group
