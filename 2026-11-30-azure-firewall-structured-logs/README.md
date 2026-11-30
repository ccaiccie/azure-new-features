# Azure Firewall Structured Logs — Safe-by-Default Terraform & Azure CLI Lab

This lab accompanies the **Network Technician** lesson on **Azure Firewall Structured Logs (Resource-Specific Tables)**.

## Safety Guarantee (Zero Billable Resources by Default)

All `enable_*` variables in [`variables.tf`](variables.tf) default to `false`. Running `terraform init`, `terraform plan`, or `terraform apply` with default settings creates **zero** Azure Firewalls, **zero** Log Analytics workspaces, **zero** Storage accounts, and **zero** Event Hubs.

> **Cost Warning (Opt-In Only):** If you set any `enable_*` flag to `true` in your own `terraform.tfvars` (or run `cli-walkthrough.sh` with `DRY_RUN=false`), Azure Firewall, Log Analytics workspaces, Azure Storage, and Event Hubs can incur Azure charges. Review the official pricing pages before deploying and run `terraform destroy` immediately when done:
> - Azure Firewall pricing: https://azure.microsoft.com/pricing/details/azure-firewall/
> - Azure Monitor pricing: https://azure.microsoft.com/pricing/details/monitor/

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform >= 1.5 and `hashicorp/azurerm` ~> 4.0 provider configuration |
| `variables.tf` | Safe-by-default `enable_*` flags (all `false`) and official `AZFW*` category list |
| `main.tf` | Opt-in Azure Firewall, destinations, and `azurerm_monitor_diagnostic_setting` (`log_analytics_destination_type = "Dedicated"`) plus optional second diagnostic setting for legacy `AzureDiagnostics` mode |
| `outputs.tf` | Displays safety status and opt-in resource names |
| `terraform.tfvars.example` | Copy to `terraform.tfvars` only if you want to opt in |
| `cli-walkthrough.sh` | Safe dry-run-by-default (`DRY_RUN=true`) Azure CLI walkthrough |
| `.gitignore` | Keeps state files and local `terraform.tfvars` out of Git |

## Quick Start (Zero-Cost Validation)

```bash
terraform init -backend=false
terraform validate
```

If you are authenticated to Azure and want to confirm zero resources are planned:

```bash
terraform init
terraform plan
# Plan: 0 to add, 0 to change, 0 to destroy.
```

## Safe CLI Walkthrough (Dry Run)

```bash
bash ./cli-walkthrough.sh
```

Because `DRY_RUN=true` is the default, the script prints the official `az monitor diagnostic-settings` commands without making any changes in Azure.

## Official Resource-Specific Categories Covered

| Diagnostic Category | Log Analytics Table | Notes |
| --- | --- | --- |
| `AZFWNetworkRule` | `AZFWNetworkRule` | Network rule data-plane matches and default-action denials |
| `AZFWNatRule` | `AZFWNatRule` | **Official caveat:** logs only when a DNAT rule match occurs; no log is generated if there is no match |
| `AZFWApplicationRule` | `AZFWApplicationRule` | Application rule matches |
| `AZFWThreatIntel` | `AZFWThreatIntel` | Threat Intelligence events |
| `AZFWIdpsSignature` | `AZFWIdpsSignature` | Packets matched with one or more IDPS signatures (Premium SKU) |
| `AZFWDnsQuery` | `AZFWDnsQuery` | DNS proxy events |
| `AZFWDnsAdditional` | `AZFWDnsFlowTrace` | Client, firewall, and DNS server proxy data |
| `AZFWFqdnResolveFailure` | `AZFWInternalFqdnResolutionFailure` | Internal FQDN resolution failures |
| `AZFWApplicationRuleAggregation` | `AZFWApplicationRuleAggregation` | Hourly aggregated data for Policy Analytics |
| `AZFWNetworkRuleAggregation` | `AZFWNetworkRuleAggregation` | Hourly aggregated data for Policy Analytics |
| `AZFWNatRuleAggregation` | `AZFWNatRuleAggregation` | Hourly aggregated data for Policy Analytics |
| `AZFWFatFlow` | `AZFWFatFlow` | Top flow (Fat Flows) highest-throughput connections |
| `AZFWFlowTrace` | `AZFWFlowTrace` | Flow trace with `SYN`, `SYN-ACK`, `FIN`, `FIN-ACK`, `RST`, and `INVALID` flags |

## Sample Official-Style KQL Query (`AZFWNetworkRule`)

```kql
AZFWNetworkRule
| where TimeGenerated > ago(1h)
| where Action == "Deny"
| project
    TimeGenerated,
    Action,
    ActionReason,
    SourceIp,
    SourcePort,
    DestinationIp,
    DestinationPort,
    Protocol,
    Policy,
    RuleCollectionGroup,
    RuleCollection,
    Rule
| order by TimeGenerated desc
| take 50
```

## Official Sources

- Monitor Azure Firewall logs and metrics: https://learn.microsoft.com/en-us/azure/firewall/monitor-firewall
- Azure Firewall monitoring data reference: https://learn.microsoft.com/en-us/azure/firewall/monitor-firewall-reference
- `AZFWNetworkRule` table reference: https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/azfwnetworkrule
- `AZFWNatRule` table reference: https://learn.microsoft.com/en-us/azure/azure-monitor/reference/tables/azfwnatrule
- Terraform `azurerm_monitor_diagnostic_setting`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting
- Azure Firewall pricing: https://azure.microsoft.com/pricing/details/azure-firewall/
- Azure Monitor pricing: https://azure.microsoft.com/pricing/details/monitor/
