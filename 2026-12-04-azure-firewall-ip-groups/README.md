# Azure Firewall IP Groups — Safe-by-Default Policy-Only Lab

This lab demonstrates official **Azure Firewall IP Groups** with Terraform (`hashicorp/azurerm`) and the Azure CLI (`az network ip-group`), using RFC 5737 documentation address ranges only (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`).

## Safety & Cost Guardrails

- **Zero resources by default:** Every `enable_*` variable (`enable_resource_group`, `enable_ip_groups`, `enable_firewall_policy`, `enable_rule_collection_group`) defaults to `false`. Running `terraform plan` or `terraform apply` without changing those flags creates **nothing**.
- **Policy-only layout:** There is **no** `azurerm_firewall` resource anywhere in this lab. Azure Firewall deployments are billed per deployment hour (partial hours billed as full hours) plus data processing per GB; always check the official [Azure Firewall Pricing](https://azure.microsoft.com/en-us/pricing/details/azure-firewall/) page for your region and SKU before deploying a firewall.
- **No wildcards:** Input validation blocks on all prefix variables reject `*`, `0.0.0.0/0`, and `::/0`.
- **Dry-run CLI script:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and prints commands without calling Azure.

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/azurerm` provider constraints with placeholder subscription ID |
| `variables.tf` | Safe-by-default `enable_*` flags (`false`) and RFC 5737 prefix lists with wildcard-rejection validation |
| `main.tf` | `azurerm_resource_group`, `azurerm_ip_group` (inline `cidrs`), `azurerm_ip_group` + `azurerm_ip_group_cidr` (standalone, with `ignore_changes = [cidrs]`), `azurerm_firewall_policy`, and `azurerm_firewall_policy_rule_collection_group` |
| `outputs.tf` | Lab mode summary and resource IDs (`null` when disabled) |
| `terraform.tfvars.example` | Example variable overrides with all flags set to `false` |
| `cli-walkthrough.sh` | Official Azure CLI walkthrough (`EXECUTE=0` dry run by default) |
| `expand_ip_groups.py` | Local offline Python helper that expands IP Group references into an effective prefix table |

## Quick Offline Checks (No Azure Sign-In Required)

```bash
# 1. Format and validate Terraform offline
terraform fmt -check
terraform init -backend=false
terraform validate

# 2. Preview the Azure CLI workflow (dry run)
bash cli-walkthrough.sh

# 3. Expand IP Group rule references offline into a prefix table
python3 expand_ip_groups.py
```

## Important Terraform Registry Note

Per the official `hashicorp/azurerm` documentation, **do not mix** inline `cidrs` on `azurerm_ip_group` with standalone `azurerm_ip_group_cidr` resources on the same IP Group. Doing so causes a conflict and removes CIDRs. In `main.tf`, `branch_offices` and `shared_services` use inline `cidrs`, while `partner_ingress` uses standalone `azurerm_ip_group_cidr` resources with `lifecycle { ignore_changes = [cidrs] }`.

## Official Documentation Sources

- [IP Groups in Azure Firewall](https://learn.microsoft.com/en-us/azure/firewall/ip-groups)
- [Azure Firewall Policy rule sets](https://learn.microsoft.com/en-us/azure/firewall/policy-rule-sets)
- [Azure Firewall rule processing logic](https://learn.microsoft.com/en-us/azure/firewall/rule-processing)
- [Azure Firewall FAQ](https://learn.microsoft.com/en-us/azure/firewall/firewall-faq)
- [Azure Firewall best practices](https://learn.microsoft.com/en-us/azure/firewall/firewall-best-practices)
- [Monitor Azure Firewall logs and metrics](https://learn.microsoft.com/en-us/azure/firewall/monitor-firewall)
- [Azure subscription and service limits, quotas, and constraints](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits)
- [Azure CLI: az network ip-group](https://learn.microsoft.com/en-us/cli/azure/network/ip-group?view=azure-cli-latest)
- [Azure CLI: az network firewall policy](https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy?view=azure-cli-latest)
- [Azure CLI: az network firewall policy rule-collection-group](https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy/rule-collection-group?view=azure-cli-latest)
- [Azure CLI: az network firewall policy rule-collection-group collection](https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy/rule-collection-group/collection?view=azure-cli-latest)
- [Azure Firewall Pricing](https://azure.microsoft.com/en-us/pricing/details/azure-firewall/)
- [Terraform Registry: azurerm_ip_group](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/ip_group)
- [Terraform Registry: azurerm_ip_group_cidr](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/ip_group_cidr)
- [Terraform Registry: azurerm_firewall_policy](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy)
- [Terraform Registry: azurerm_firewall_policy_rule_collection_group](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy_rule_collection_group)
- [Terraform Registry: azurerm_resource_group](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group)
