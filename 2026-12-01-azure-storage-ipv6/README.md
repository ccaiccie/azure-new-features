# Azure Storage Native IPv6 Support (Public Preview) — Safe-by-Default Lab

Intended repository path: `ccaiccie/azure-new-features/2026-12-01-azure-storage-ipv6`

## Safety and Cost Warning

- **Do not publish IPv6 endpoints on a production storage account** during public preview.
- **Do not leave a public preview storage endpoint open to the internet.** Keep your storage firewall in default-deny posture and allow only known client prefixes or trusted services.
- **Zero billable resources by default:** Every `enable_*` flag in `variables.tf` defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run only). Running `terraform plan` or `terraform apply` without editing flags deploys nothing.
- Per Microsoft's official announcement, there is no extra charge to enable IPv6 endpoints, but standard Azure Storage transaction and capacity charges apply to any storage account you opt in to create.

## What This Lab Covers

1. **Terraform (`main.tf`, `variables.tf`, `outputs.tf`):**
   - Safe-by-default scaffolding for a non-production `StorageV2` account using `MicrosoftRouting` (required because Internet routing preference is not supported for IPv6 preview).
   - Optional default-deny `azurerm_storage_account_network_rules` without virtual network service endpoint rules (per Microsoft Learn, service endpoints do not currently support IPv6 and configuring a VNet rule blocks IPv6 clients from reaching the IPv6 public endpoint).
   - Note on provider schema: Because `publishIpv6Endpoint` is a brand-new public preview property announced November 30, 2026, toggling `publishIpv6Endpoint = true` is performed via the documented Azure CLI command in `cli-walkthrough.sh` (or the Azure Portal under `Security + networking > Networking > Internet Protocol`).
2. **Azure CLI Walkthrough (`cli-walkthrough.sh`):**
   - Dry-run by default (`EXECUTE=0`).
   - Registers `Microsoft.Storage/AllowPublishingIPv6Endpoints` and verifies `RegistrationState` is `Registered`.
   - Enables `--publish-ipv6-endpoint=true` on the StorageV2 account.
   - Verifies account kind, routing preference, and firewall posture.
   - Checks DNS `AAAA` resolution and native IPv6 HTTPS reachability for `https://<account>-ipv6.blob.core.windows.net`.
   - Includes the rollback command (`--publish-ipv6-endpoint=false`).

## Quick Validation (Zero Cloud Changes)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Opt-In Deployment (Non-Production Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `enable_resource_group = true`, `enable_storage_account = true`, and optionally `enable_storage_firewall_rules = true` with your own lab IP.
3. Run `terraform plan` and `terraform apply`.
4. Review and run `cli-walkthrough.sh` with `EXECUTE=1` and your non-production `SUBSCRIPTION_ID`, `RESOURCE_GROUP`, and `STORAGE_ACCOUNT`.
5. Tear down when finished: `terraform destroy`.

## Official Sources

- [Public Preview: Connect natively over IPv6 for Azure Storage (Microsoft Tech Community)](https://techcommunity.microsoft.com/blog/azurestorageblog/public-preview-connect-natively-over-ipv6-for-azure-storage/4576695)
- [Enable IPv6 endpoints for Azure Storage (preview) (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/storage/common/storage-ipv6-endpoints)
- [Azure Updates ID 582247: Public Preview: IPv6 support for Azure Storage](https://azure.microsoft.com/updates?id=582247)
- [Configure Azure Private Link over IPv6 (Preview) (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/private-link/private-link-ipv6)
