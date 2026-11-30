# Azure Public IP Prefixes — Safe-by-Default Terraform & Azure CLI Lab

Companion lab for the **Network Technician** lesson on **Azure Public IP Address Prefixes** (`ccaiccie/azure-new-features/2026-11-30-azure-public-ip-prefix`).

## Safety & Cost Warning

- **Safe by default:** All `enable_*` flags in `variables.tf` default to `false`. Running `terraform plan` or `terraform apply` without editing flags creates **zero** Azure resources and incurs **zero** charges.
- **CLI dry-run by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands unless you explicitly pass `EXECUTE=1`.
- **Billing notice:** Public IP Prefixes are billed per IP address in the reserved prefix (whether or not individual Public IP resources have been derived). Review the official Azure Public IP Address pricing page before opting in, and always run `terraform destroy` or `az group delete` when done.

## What This Lab Demonstrates

1. Creating a contiguous **Standard SKU** Public IP Address Prefix (`azurerm_public_ip_prefix` / `az network public-ip prefix create`) with an official CIDR length (`/28`, `/29`, `/30`, or `/31` for IPv4; `/124`–`/127` for IPv6).
2. Deriving a **Static Standard SKU** Public IP address (`azurerm_public_ip` with `public_ip_prefix_id` / `az network public-ip create --public-ip-prefix`) from that reserved range.
3. Safe teardown order: dissociating and deleting derived Public IP resources before deleting the Public IP Prefix.

## Terraform Quickstart (Zero-Cost Validation First)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To test against an Azure subscription (opt-in, billable):

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set enable_resource_group, enable_public_ip_prefix,
# and enable_derived_public_ip to true only when ready.
terraform init
terraform plan
terraform apply
# When finished, clean up immediately:
terraform destroy
```

## Azure CLI Walkthrough

```bash
# Dry run (default, EXECUTE=0):
bash cli-walkthrough.sh

# Live execution (opt-in, billable):
EXECUTE=1 bash cli-walkthrough.sh
```

## Official Documentation Sources

- [Public IP address prefix overview (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-address-prefix)
- [Quickstart: Create a public IP address prefix using the Azure CLI (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/create-public-ip-prefix-cli)
- [Public IP addresses overview (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-addresses)
- [Azure subscription and service limits — Networking limits (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits#networking-limits)
- [Azure Public IP Address pricing](https://azure.microsoft.com/pricing/details/ip-addresses/)
- [Terraform `azurerm_public_ip_prefix` resource](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip_prefix)
- [Terraform `azurerm_public_ip` resource](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip)
