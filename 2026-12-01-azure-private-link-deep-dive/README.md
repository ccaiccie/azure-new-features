# Azure Private Link Deep Dive — Safe-by-Default Terraform Lab

Intended repository path: `ccaiccie/azure-new-features/2026-12-01-azure-private-link-deep-dive/lab`

This lab accompanies the **Network Technician** class **Azure Private Link Deep Dive: Private Endpoints, Private Link Services, and Private DNS**. It demonstrates an Azure Storage (`blob` subresource) Private Endpoint skeleton integrated with the official `privatelink.blob.core.windows.net` Private DNS zone, a Virtual Network Link, and an automated Private DNS Zone Group.

## Cost Safety Guardrail (Zero-Billable Defaults)

All provisioning feature flags in `variables.tf` default to **`false`**:

| Variable | Default | Purpose |
| :--- | :---: | :--- |
| `enable_foundation` | `false` | Resource Group, Consumer VNet (`10.10.0.0/16`), Private Endpoint subnet (`10.10.2.0/24`) |
| `enable_storage_account` | `false` | GPv2 Azure Storage Account skeleton (`Standard_LRS`) |
| `enable_private_endpoint` | `false` | Billable Azure Private Endpoint (`blob` subresource) |
| `enable_private_dns_zone` | `false` | Billable `privatelink.blob.core.windows.net` Private DNS Zone, VNet Link, and Zone Group |

Running `terraform init` and `terraform plan` with the default values creates **zero** billable private endpoints, **zero** Private DNS zones, and **zero** storage accounts. You do **not** need to provision paid Azure resources to complete the walkthrough.

> **Cost Warning:** If you opt in by setting the flags to `true`, Azure bills Private Endpoints hourly (partial hours billed as full hours), Private Link data processed per GB, Azure Private DNS zones per hosted zone and query, and Storage usage. Always verify current regional rates at https://azure.microsoft.com/en-us/pricing/details/private-link/ and destroy lab resources the **same day**.

## 1. Zero-Cost Validation Walkthrough

Validate syntax and confirm zero planned resources without provisioning anything:

```bash
cd lab
terraform init -backend=false
terraform fmt -check
terraform validate
```

If you are authenticated to an Azure sandbox subscription and want to verify the zero-resource plan:

```bash
terraform init
terraform plan
# Expected: No changes. Your infrastructure matches the configuration.
```

## 2. Optional Sandbox Opt-In (Paid Resources)

Only if you explicitly choose to test in a disposable sandbox subscription:

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and set:
#   enable_foundation       = true
#   enable_storage_account  = true
#   enable_private_endpoint = true
#   enable_private_dns_zone = true
terraform plan
terraform apply
```

### Verify Private DNS Resolution

From a test VM inside the consumer VNet (or through a linked hub/on-premises conditional forwarder):

```bash
nslookup <storage_account_blob_fqdn>
```

Confirm the lookup follows the public CNAME (`<account>.privatelink.blob.core.windows.net`) and returns the `10.10.2.x` private IP from `private_endpoint_private_ip`. Only after verifying private access should you test setting `storage_public_access_enabled = false`.

## 3. Mandatory Same-Day Destroy & Cleanup

Tear down every optional resource the same day:

```bash
terraform destroy
```

Then confirm in the Azure Portal under **Private Link Center** and **Resource groups**:
1. Zero lab Private Endpoints remain.
2. Zero lab Private DNS Zones (`privatelink.blob.core.windows.net`) remain.
3. The `rg-pllab-privatelink` resource group and Storage Account are completely removed.

## Excluded Files

Never commit `.terraform/`, `*.tfstate`, `*.tfstate.*`, `terraform.tfvars`, or Azure credentials/secrets.

## Official Documentation References

- Azure Private Link overview: https://learn.microsoft.com/en-us/azure/private-link/private-link-overview
- Private Endpoint DNS zone values: https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-dns
- Manage subnet network policies for Private Endpoints: https://learn.microsoft.com/en-us/azure/private-link/disable-private-endpoint-network-policy
- Azure Private Link pricing: https://azure.microsoft.com/en-us/pricing/details/private-link/
- Terraform `azurerm_private_endpoint`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint
