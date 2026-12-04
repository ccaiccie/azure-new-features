# Azure Firewall Policy Hierarchy: Parent, Child, and Safe Lab

A safe-by-default Terraform and Azure CLI lab demonstrating official **Azure Firewall Policy hierarchy** concepts:

- Creating a **parent (base) firewall policy** owned by a central security team and a **child firewall policy** owned by an application team using `base_policy_id`.
- Enforcing the **same-region rule**: both parent and child policies reside in the same Azure region (`var.location`), while a policy can still be associated with Azure Firewalls in any region.
- Demonstrating **rule collection priority with inheritance**: inherited network rule collections are always evaluated before child network rule collections, inherited application rule collections are always evaluated before child application rule collections, and network rule collections still run before application rule collections.
- Demonstrating the **NAT exception**: NAT (DNAT) rule collections are not inherited from the parent policy, so the child policy defines its own `nat_rule_collection`.
- Demonstrating **Threat Intelligence inheritance**: parent set to `Alert` (Alert only) and child set to `Deny` (Alert and deny — stricter override only; child cannot weaken or disable), plus Threat Intelligence allowlist inheritance where the child appends additional IP addresses.
- Explaining the **security-team base + application-team child operating model** and custom Microsoft Entra roles (`Microsoft.Network/firewallPolicies/ruleCollectionGroups/write`) to protect the base policy from accidental removal.

> **Cost and Safety Warning**
>
> All `enable_*` flags in `variables.tf` default to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero Azure resources**.
>
> - **Azure Firewall Policy pricing**: Per the official Azure Firewall Manager policy overview, a policy with zero or one firewall association is free of charge, and a policy with multiple firewall associations is billed at a fixed rate.
> - **Azure Firewall instance pricing**: An Azure Firewall instance bills by the hour. For that reason, `enable_firewall_instance` defaults to `false` and should only be enabled if you intentionally opt in and plan to run `terraform destroy` promptly.
> - Prices vary by region. Always verify current rates on the official Azure Firewall and Azure Firewall Manager pricing pages before deploying.

## Lab Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/azurerm` provider version constraints |
| `variables.tf` | Region, SKU, RFC 5737 sample IPs, Threat Intelligence modes, and safe-by-default `enable_*` flags |
| `main.tf` | Parent policy, parent rule collection group, child policy (`base_policy_id`), child rule collection group (including child-only DNAT), and optional billable firewall instance |
| `outputs.tf` | Resource IDs for created policies, rule collection groups, and optional firewall |
| `terraform.tfvars.example` | Example variable file with all `enable_*` flags set to `false` |
| `cli-walkthrough.sh` | Official Azure CLI walkthrough (`EXECUTE=0` dry-run by default) plus PowerShell custom role pointer |
| `.gitignore` | Ignores `.terraform/`, state files, `.tfvars`, secrets, keys, and VM files |

## Validate Locally (Zero Azure Resources, Zero Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

Preview the dry-run Azure CLI walkthrough without touching Azure:

```bash
bash cli-walkthrough.sh
```

## Optional Deployment (Opt-In Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Flip only the `enable_*` flags you want to test (for example, `enable_resource_group`, `enable_parent_policy`, `enable_child_policy`, `enable_parent_rule_collection_group`, and `enable_child_rule_collection_group` to test policy inheritance without creating a billable hourly firewall).
3. Keep `enable_firewall_instance = false` unless you intentionally want to deploy an hourly-billed Azure Firewall instance.
4. Run `terraform init`, `terraform plan`, and `terraform apply`.
5. Clean up when finished with `terraform destroy`.

## Official Documentation Sources

- Azure Firewall Manager policy overview: https://learn.microsoft.com/en-us/azure/firewall-manager/policy-overview
- Use Azure Firewall policy to define a rule hierarchy: https://learn.microsoft.com/en-us/azure/firewall-manager/rule-hierarchy
- Azure Firewall Manager overview: https://learn.microsoft.com/en-us/azure/firewall-manager/overview
- Quickstart: Create an Azure Firewall policy: https://learn.microsoft.com/en-us/azure/firewall-manager/quick-firewall-policy
- Migrate Azure Firewall configurations to Azure Firewall policy: https://learn.microsoft.com/en-us/azure/firewall-manager/migrate-to-policy
- Azure Firewall policy rule sets: https://learn.microsoft.com/en-us/azure/firewall/policy-rule-sets
- Azure Firewall rule processing logic: https://learn.microsoft.com/en-us/azure/firewall/rule-processing
- Azure Firewall overview: https://learn.microsoft.com/en-us/azure/firewall/overview
- Azure Firewall features by SKU: https://learn.microsoft.com/en-us/azure/firewall/features-by-sku
- Choose the right Azure Firewall SKU: https://learn.microsoft.com/en-us/azure/firewall/choose-firewall-sku
- Tutorial: Deploy and configure Azure Firewall and policy: https://learn.microsoft.com/en-us/azure/firewall/tutorial-firewall-deploy-portal-policy
- Deploy Azure Firewall using Terraform: https://learn.microsoft.com/en-us/azure/firewall/deploy-terraform
- Azure Firewall FAQ: https://learn.microsoft.com/en-us/azure/firewall/firewall-faq
- ARM/Bicep template reference (`Microsoft.Network/firewallPolicies`): https://learn.microsoft.com/en-us/azure/templates/microsoft.network/firewallpolicies
- Azure CLI `az network firewall policy`: https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy?view=azure-cli-latest
- Azure Firewall pricing: https://azure.microsoft.com/en-us/pricing/details/azure-firewall/
- Azure Firewall Manager pricing: https://azure.microsoft.com/en-us/pricing/details/firewall-manager/
- Terraform `azurerm_firewall_policy`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy
- Terraform `azurerm_firewall_policy_rule_collection_group`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy_rule_collection_group
