# Azure DNS Alias Records — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Azure DNS alias record sets** (intended public repository path: `ccaiccie/azure-new-features/2026-12-01-azure-dns-alias-records`).

> **Production & Cost Safety Warning**
> - **Do NOT point a production DNS zone at any lab resource.**
> - **Do NOT modify production alias targets from this lab.**
> - Test only in an isolated sandbox Azure subscription with a dedicated non-production DNS zone.
> - Every `enable_*` boolean variable defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run print mode). Running `terraform apply` or `bash cli-walkthrough.sh` with defaults creates **zero billable resources**.
> - When you opt in and finish testing, run `terraform destroy` (or delete the sandbox resource group) promptly.

## What This Lab Demonstrates (Per Official Microsoft Learn Docs)

1. **Standard SKU Public IP Alias (`web01`)** — An `A` alias record set using `target_resource_id` bound to a Standard SKU `azurerm_public_ip`.
2. **Same-Zone Record Set Alias (`test` -> `server`)** — An `A` alias record set pointing to another `A` record set in the same Azure DNS zone.
3. **Zone Apex Alias (`@`)** — An `A` alias record set at the DNS zone apex (`@`), demonstrating apex support where standard `CNAME` records are prohibited by the DNS protocol.
4. **Azure CLI Walkthrough (`cli-walkthrough.sh`)** — Dry-run-by-default (`EXECUTE=0`) script covering `Microsoft.Network` provider registration, alias creation with `--target-resource`, control-plane inspection (`az network dns record-set a show`), data-plane `nslookup` against Azure DNS name servers, and cleanup.

## Quick Start (Zero-Cost Validation)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Opting In (Sandbox Subscription Only)

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Edit `terraform.tfvars` to set a non-production `dns_zone_name` and flip `enable_dns_zone = true` plus whichever alias scenarios you want to test (`enable_public_ip_alias`, `enable_same_zone_alias`, `enable_apex_alias`).
3. Ensure the `Microsoft.Network` resource provider is registered in your subscription (and in both subscriptions if testing cross-subscription targets):
   ```bash
   az provider register --namespace Microsoft.Network
   ```
4. Plan, apply, verify using the `nslookup` commands printed in `terraform output`, and destroy when finished:
   ```bash
   terraform init
   terraform plan
   terraform apply
   terraform destroy
   ```

## Azure CLI Walkthrough

Preview every command without modifying Azure (default `EXECUTE=0`):

```bash
bash cli-walkthrough.sh
```

To run against your logged-in sandbox subscription, explicitly set `EXECUTE=1`:

```bash
EXECUTE=1 RG_NAME="rg-azure-dns-alias-lab" ZONE_NAME="lab-alias-example.com" bash cli-walkthrough.sh
```

## Official References

- [Alias records overview - Azure DNS](https://learn.microsoft.com/en-us/azure/dns/dns-alias)
- [Tutorial: Create an alias record to refer to an Azure public IP address](https://learn.microsoft.com/en-us/azure/dns/tutorial-alias-pip)
- [Tutorial: Create an alias record to refer to a zone resource record](https://learn.microsoft.com/en-us/azure/dns/tutorial-alias-rr)
- [Azure DNS FAQ](https://learn.microsoft.com/en-us/azure/dns/dns-faq)
