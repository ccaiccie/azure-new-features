# Azure Firewall DNAT Rules — Safe-by-Default Lab

Intended public path: `ccaiccie/azure-new-features/2026-12-04-azure-firewall-dnat-rules`

## Overview

This lab demonstrates how to define **Azure Firewall Policy DNAT (Destination Network Address Translation)** rules using official `hashicorp/azurerm` Terraform resources and Azure CLI commands.

- **Safe by default:** Every `enable_*` flag in `variables.tf` defaults to `false`, so `terraform apply` creates **zero** billable Azure resources unless you explicitly opt in.
- **No wildcard sources:** `dnat_source_addresses` defaults to an RFC 5737 documentation CIDR (`198.51.100.10/32`) and includes a Terraform `validation` block that rejects `*`, `0.0.0.0/0`, and `::/0`.
- **Dry-run CLI script:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and prints the exact `az network firewall policy` commands without contacting Azure.

## Cost Warning

> **Important:** An Azure Firewall bills a fixed hourly deployment fee (partial hours are billed as full hours) plus a data processing fee per gigabyte, and Standard Public IP addresses also bill per hour. Prices vary by region and SKU. Always verify current pricing on the official Azure pricing pages before enabling any `enable_*` flag, and destroy lab resources immediately when finished.

## Lab Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/azurerm` provider constraints |
| `variables.tf` | All inputs, RFC 5737 defaults, wildcard-rejection validation, and `enable_*` flags (all `false`) |
| `main.tf` | `azurerm_firewall_policy`, `azurerm_firewall_policy_rule_collection_group` (`nat_rule_collection`), `azurerm_firewall`, `azurerm_public_ip`, and workload route table |
| `outputs.tf` | Dry-run summary of opt-in flags and planned DNAT translation |
| `terraform.tfvars.example` | Safe placeholder variable file |
| `cli-walkthrough.sh` | Dry-run Azure CLI walkthrough (`EXECUTE=0` by default) |
| `.gitignore` | Excludes state files, `.terraform/`, secrets, and local overrides |

## Safe Validation (No Azure Login Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Official Documentation Sources

- [Tutorial: Filter inbound Internet traffic with Azure Firewall policy DNAT using the Azure portal](https://learn.microsoft.com/en-us/azure/firewall/tutorial-firewall-dnat-policy)
- [Azure Firewall rule processing logic](https://learn.microsoft.com/en-us/azure/firewall/rule-processing)
- [Configure Azure Firewall policy rule sets](https://learn.microsoft.com/en-us/azure/firewall/policy-rule-sets)
- [Azure Firewall FAQ](https://learn.microsoft.com/en-us/azure/firewall/firewall-faq)
- [Azure Firewall SNAT private IP address ranges](https://learn.microsoft.com/en-us/azure/firewall/snat-private-range)
- [IP Groups in Azure Firewall](https://learn.microsoft.com/en-us/azure/firewall/ip-groups)
- [Monitor Azure Firewall](https://learn.microsoft.com/en-us/azure/firewall/monitor-firewall)
- [Best practices for Azure Firewall performance](https://learn.microsoft.com/en-us/azure/firewall/firewall-best-practices)
- [Choose the right Azure Firewall SKU](https://learn.microsoft.com/en-us/azure/firewall/choose-firewall-sku)
- [Azure Firewall in a multi-hub and spoke topology](https://learn.microsoft.com/en-us/azure/firewall/firewall-multi-hub-spoke)
- [Firewall and Application Gateway for virtual networks](https://learn.microsoft.com/en-us/azure/architecture/example-scenario/gateway/firewall-application-gateway)
- [Azure CLI: az network firewall policy](https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy?view=azure-cli-latest)
- [Azure CLI: az network firewall policy rule-collection-group](https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy/rule-collection-group?view=azure-cli-latest)
- [Azure CLI: az network firewall policy rule-collection-group collection](https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy/rule-collection-group/collection?view=azure-cli-latest)
- [Azure Firewall Pricing](https://azure.microsoft.com/en-us/pricing/details/azure-firewall/)
- [IP Addresses Pricing](https://azure.microsoft.com/en-us/pricing/details/ip-addresses/)
- [Terraform azurerm_firewall_policy](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy)
- [Terraform azurerm_firewall_policy_rule_collection_group](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy_rule_collection_group)
- [Terraform azurerm_firewall](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall)
- [Terraform azurerm_public_ip](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip)
