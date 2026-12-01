# Azure Private Endpoint DNS Zone Groups — Safe-by-Default Lab

This lab demonstrates how to attach an Azure Private Endpoint to an Azure Private DNS Zone using a **Private DNS Zone Group** in both **Terraform** (`azurerm_private_endpoint` `private_dns_zone_group` block) and **Azure CLI** (`az network private-endpoint dns-zone-group`).

## Safety & Cost Notice

- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **0 Azure resources**.
- **Dry-run CLI script by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly run `EXECUTE=1 bash cli-walkthrough.sh`.
- **Billing note (per official Azure docs):** There is no separate listed charge for a Private DNS zone group configuration itself, but the underlying **Azure Private Endpoint** (hourly + data processed), **Azure Private DNS zone** (hosted zone + queries), and **Storage Account** are billable resources when enabled. Always destroy lab resources (`terraform destroy` or `az group delete`) when finished.

## Files

- `versions.tf` — Terraform and `hashicorp/azurerm` provider version constraints.
- `variables.tf` — Opt-in `enable_*` booleans (all `false` by default) and network/DNS parameters.
- `main.tf` — Conditional resource group, VNet, subnet, Storage Account, `privatelink.blob.core.windows.net` Private DNS zone, VNet link, and `azurerm_private_endpoint` with dynamic `private_dns_zone_group`.
- `outputs.tf` — Safety mode confirmation, zone name, private IP, and zone group attachment flag.
- `terraform.tfvars.example` — Template variable file (keep all `enable_* = false` until ready).
- `cli-walkthrough.sh` — Safe dry-run (`EXECUTE=0`) Azure CLI create, verify, remove, delete, and cleanup commands.
- `.gitignore` — Excludes `.terraform/`, state files, `*.tfvars`, secrets, and VM disk images.

## Quick Verification (Zero Cost, No Azure Login Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Optional Live Deployment (Opt-In)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Choose a globally unique `storage_account_name`.
3. Set the desired `enable_*` flags to `true`.
4. Run `terraform init`, `terraform plan`, and `terraform apply`.
5. Verify DNS A records inside `privatelink.blob.core.windows.net`.
6. Tear down all resources with `terraform destroy`.

## Official Sources

- Azure Private Endpoint DNS configuration: https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-dns
- Azure Private Endpoint DNS integration scenarios & DNS zone groups: https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-dns-integration
- Terraform `azurerm_private_endpoint` resource documentation: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint
- Azure Private Link pricing: https://azure.microsoft.com/pricing/details/private-link/
- Azure DNS pricing: https://azure.microsoft.com/pricing/details/dns/
