# Azure Custom IP Address Prefix (BYOIP) — Safe-by-Default Terraform & Azure CLI Lab

This lab demonstrates the official HashiCorp Terraform `azurerm` resource shapes and Azure CLI lifecycle commands for **Azure Custom IP Address Prefixes (BYOIP)** without onboarding a real customer IP range or creating billable prefix resources by default.

## Safe-by-Default Design

- `create_resource_group = false` (default)
- `enable_custom_ip_prefix = false` (default)
- `enable_public_ip_prefix = false` (default)
- `custom_ip_prefix_cidr = "203.0.113.0/24"` (RFC 5737 documentation placeholder)
- `cli-flow.sh` defaults to `DRY_RUN=true` so it prints the official CLI commands without modifying any subscription.

Running `terraform init` and `terraform plan` with defaults produces **0 resources to add, 0 to change, 0 to destroy**.

## Files

- `versions.tf` — Terraform and `hashicorp/azurerm` provider constraints
- `variables.tf` — Safe-by-default flags, zonal parameters, ROA and signed-message inputs
- `main.tf` — Conditional `azurerm_resource_group`, `azurerm_custom_ip_prefix`, and derived `azurerm_public_ip_prefix`
- `outputs.tf` — Safe-mode status and conditional resource IDs
- `terraform.tfvars.example` — Annotated example variables file
- `cli-flow.sh` — Dry-run Azure CLI lifecycle reference script
- `.gitignore` — Excludes `.terraform/`, state files, `.tfvars`, and signing keys/certificates

## Quick Validation (Zero-Cost)

```bash
terraform init -backend=false
terraform validate
terraform plan
```

To inspect the official Azure CLI workflow safely without running live changes:

```bash
bash cli-flow.sh
```

## Official Teardown / Decommission & Cleanup Order

If you ever enable this lab against a real owned prefix in a real Azure subscription, follow the official Microsoft Learn teardown sequence **before** modifying or deleting your RIR Route Origin Authorization (ROA):

### Unified Model Order
1. Dissociate and delete all derived Standard SKU Public IP addresses and `azurerm_public_ip_prefix` resources.
2. **Decommission** the Custom IP Prefix (`az network custom-ip prefix update --state decommission` or set `commissioning_enabled = false`). Allow 3–4 hours for advertisement removal (`CommissionedState` returns to `Provisioned`).
3. **Deprovision** the Custom IP Prefix (`az network custom-ip prefix update --state deprovision`). Allow 30–60 minutes (`CommissionedState` becomes `Deprovisioned`).
4. **Delete** the Custom IP Prefix (`az network custom-ip prefix delete` or `terraform destroy`).
5. Only after decommission/deprovision completes, update or remove your RIR ROA authorizing AS 8075 (public cloud) or AS 8070 (US Gov).

### Global / Regional Model Order
1. Decommission the **global (parent)** Custom IP Prefix (stops Microsoft WAN advertisement).
2. Delete all derived Public IP Prefixes created from regional Custom IP Prefixes.
3. Decommission all **regional (child)** Custom IP Prefixes.
4. Deprovision all **regional (child)** Custom IP Prefixes.
5. Deprovision and delete the **global (parent)** Custom IP Prefix.

### Terraform Cleanup
Once any commissioned prefix has been safely decommissioned and deprovisioned:

```bash
terraform destroy
```

## Official References

- [Custom IP address prefix (BYOIP) overview](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/custom-ip-address-prefix)
- [Create a custom IPv4 address prefix in Azure](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/create-custom-ip-address-prefix-portal)
- [Manage a custom IP address prefix](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/manage-custom-ip-address-prefix)
- [Terraform `azurerm_custom_ip_prefix`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/custom_ip_prefix)
- [Terraform `azurerm_public_ip_prefix`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip_prefix)
