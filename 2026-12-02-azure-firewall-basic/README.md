# Azure Firewall Basic: Safe-by-Default Terraform & Azure CLI Lab

This lab demonstrates how to plan, structure, and validate an **Azure Firewall Basic** deployment with a **Basic Firewall Policy**, mandatory **AzureFirewallManagementSubnet**, and workload **User Defined Route (UDR)**, strictly following the official Microsoft Learn documentation.

## Cost and Safety Warning

- **Do not create firewalls, public IP addresses, virtual machines, or other billable resources unless you intentionally opt in.**
- Azure Firewall bills a fixed hourly deployment charge plus a variable per-gigabyte data processing charge, and Standard Public IP addresses also incur charges.
- Every `enable_*` variable in `variables.tf` defaults to `false`, so running `terraform plan` or `terraform apply` out of the box creates **zero** billable resources.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode), printing each `az` command without executing it.

## Files in This Lab

- `versions.tf` — Terraform and `hashicorp/azurerm` provider constraints.
- `variables.tf` — Network prefixes, resource names, and opt-in `enable_*` flags (all `false` by default).
- `main.tf` — Optional Resource Group, VNet (`AzureFirewallSubnet`, `AzureFirewallManagementSubnet`, `Workload-SN`), Basic Firewall Policy with sample Network and Application rules, Azure Firewall Basic with data and management Standard Public IPs, and `0.0.0.0/0` UDR associated only with `Workload-SN`.
- `outputs.tf` — Safe-mode status and resource outputs when deployed.
- `terraform.tfvars.example` — Template variable file showing all `enable_*` flags set to `false`.
- `cli-walkthrough.sh` — Dry-run (`EXECUTE=0`) Azure CLI script matching the documented `az network firewall` and `az network firewall policy` commands.
- `.gitignore` — Excludes Terraform state, variable files, keys, and local artifacts.

## Zero-Cost Validation (Local)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Optional Live Deployment (Billable)

Only if you want to deploy in your own sandbox Azure subscription:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set the desired `enable_*` flags to `true`.
2. Run `terraform init`, `terraform plan`, and `terraform apply`.
3. When finished testing, immediately run `terraform destroy` to stop ongoing hourly charges.

## Official Microsoft Learn References

- What is Azure Firewall: https://learn.microsoft.com/en-us/azure/firewall/overview
- Azure Firewall features by SKU: https://learn.microsoft.com/en-us/azure/firewall/features-by-sku
- Choose the right Azure Firewall SKU: https://learn.microsoft.com/en-us/azure/firewall/choose-firewall-sku
- Deploy & configure Azure Firewall Basic and policy using the Azure portal: https://learn.microsoft.com/en-us/azure/firewall/deploy-firewall-basic-portal-policy
- Azure Firewall policy rule sets: https://learn.microsoft.com/en-us/azure/firewall/policy-rule-sets
- az network firewall CLI reference: https://learn.microsoft.com/en-us/cli/azure/network/firewall?view=azure-cli-latest
- az network firewall policy CLI reference: https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy?view=azure-cli-latest
