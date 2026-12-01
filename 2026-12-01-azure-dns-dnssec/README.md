# Azure Public DNS DNSSEC — Safe-by-Default Lab

Intended repository path: `ccaiccie/azure-new-features/2026-12-01-azure-dns-dnssec`

This lab pairs an opt-in Terraform configuration with a dry-run-by-default Azure CLI walkthrough (`cli-walkthrough.sh`) so you can study Azure Public DNS DNSSEC zone signing, DS record delegation, validation behavior, and safe-order unsigning without creating billable resources or modifying any production domain.

## Cost and Safety Warning

- **Do not sign a production public DNS zone** using this lab.
- **Do not publish DS records from lab values at a real parent registrar.** Publishing a mismatched or unmaintained DS record breaks DNS resolution (`SERVFAIL`) for validating resolvers.
- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates zero Azure resources.
- **Dry-run by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly opt in with `EXECUTE=1`.
- **App Service Domain note:** Per the official Microsoft Learn documentation, App Service Domain does not support DNSSEC because you cannot register a DS record with the parent zone.
- **Experimental CLI notice:** Per the official Azure CLI reference, the `az network dns dnssec-config` command group is currently marked **Experimental**.

## Official Sources

- Overview of DNSSEC - Azure Public DNS: https://learn.microsoft.com/en-us/azure/dns/dnssec
- How to sign your Azure Public DNS zone with DNSSEC: https://learn.microsoft.com/en-us/azure/dns/dnssec-how-to
- How to unsign your Azure Public DNS zone: https://learn.microsoft.com/en-us/azure/dns/dnssec-unsign
- `az network dns dnssec-config` (Azure CLI): https://learn.microsoft.com/en-us/cli/azure/network/dns/dnssec-config?view=azure-cli-latest

## Lab Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `azurerm` provider version constraints |
| `variables.tf` | Opt-in `enable_*` flags (all default `false`) and lab zone parameters |
| `main.tf` | Optional resource group, parent/child Azure Public DNS zones, and sample A record |
| `outputs.tf` | Zone names, name servers, and next-step CLI hints |
| `terraform.tfvars.example` | Example opt-in variable values (never commit real secrets) |
| `cli-walkthrough.sh` | Dry-run (`EXECUTE=0`) script covering sign, DS export, parent DS add, `dig` checks, and safe-order unsign |
| `.gitignore` | Prevents committing Terraform state, `.tfvars`, or secrets |

## Quickstart (Safe Dry-Run)

```bash
# 1. Validate Terraform configuration (creates zero resources)
terraform fmt -check
terraform init -backend=false
terraform validate

# 2. Preview the Azure CLI signing, DS, validation, and unsigning commands (dry-run)
bash cli-walkthrough.sh
```

## Opt-In Lab Deployment (Non-Production Test Domain Only)

If you want to test against a dedicated non-production domain that you control:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set a non-production `parent_zone_name`.
2. Flip the `enable_*` flags you want to test to `true`.
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Run `EXECUTE=1 RESOURCE_GROUP=<rg> PARENT_ZONE=<parent> CHILD_LABEL=secure bash cli-walkthrough.sh` to step through signing, DS inspection, validation queries, and safe-order unsigning.
5. **Before destroying or unsigning:** Remove the DS record from the parent zone first, wait for the DS record TTL to expire, confirm the zone status is `Signed but not delegated`, and only then run `az network dns dnssec-config delete` and `terraform destroy`.
