# Azure Virtual Network Encryption — Safe-by-Default Lab

This lab accompanies the **Azure Virtual Network Encryption** lecture on the Network Technician YouTube channel. It demonstrates how to configure Azure Virtual Network encryption using Terraform and the official Azure CLI commands from Microsoft Learn.

## Cost and Safety Notice

- **Zero billable resources by default:** All `enable_*` variables in `variables.tf` (`enable_lab`, `enable_peered_vnet`) default to `false`. Running `terraform plan` or `terraform apply` with defaults creates **0 resources**.
- **Dry-run CLI script by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints the official Azure CLI commands unless you explicitly run `EXECUTE=1 bash cli-walkthrough.sh`.
- Per the official Azure Virtual Network encryption FAQ, Azure Virtual Network encryption itself is a free feature within Azure Virtual Network, while standard charges apply to any virtual machines, peering traffic, or other Azure resources you deploy.

## Files in This Lab

- `versions.tf` — Terraform and `hashicorp/azurerm` provider version constraints.
- `variables.tf` — Input variables with `enable_lab = false` and `enable_peered_vnet = false` safety defaults.
- `main.tf` — Optional resource group, primary encrypted virtual network (`encryption { enforcement = "AllowUnencrypted" }`), workload subnet, and optional peered encrypted virtual network.
- `outputs.tf` — Safe outputs reflecting whether resources were created.
- `terraform.tfvars.example` — Example variable overrides.
- `cli-walkthrough.sh` — Official Azure CLI create, update, show, and cleanup commands in dry-run mode (`EXECUTE=0`).
- `.gitignore` — Excludes Terraform state, local overrides, secrets, and VM disk images.

## Quick Local Validation (No Azure Login Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Optional Deployment (Opt-In)

If you want to test creating an encrypted virtual network in your own Azure subscription:

1. Authenticate with `az login` and select your subscription.
2. Copy `terraform.tfvars.example` to `terraform.tfvars` and set `enable_lab = true`.
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Verify with `az network vnet show --resource-group rg-vnet-encryption-lab --name vnet-enc-primary --query encryption --output tsv`.
5. Run `terraform destroy` when finished so no resources remain.

## Official Microsoft Learn Sources

- What is Azure Virtual Network encryption?: https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-encryption-overview
- Create a virtual network with encryption: https://learn.microsoft.com/en-us/azure/virtual-network/how-to-create-encryption-portal
- Azure Virtual Network encryption FAQ: https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-encryption-faq
- Azure encryption overview: https://learn.microsoft.com/en-us/azure/security/fundamentals/encryption-overview
- Virtual network peering: https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-peering-overview
- Azure CLI `az network vnet`: https://learn.microsoft.com/en-us/cli/azure/network/vnet?view=azure-cli-latest
