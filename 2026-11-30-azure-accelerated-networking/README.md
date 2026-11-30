# Azure Accelerated Networking — Safe-by-Default Terraform & Azure CLI Lab

Intended repository path: `ccaiccie/azure-new-features/2026-11-30-azure-accelerated-networking`

This lab demonstrates how to configure and verify **Azure Accelerated Networking** (SR-IOV hardware offload on supported Azure VM NICs) using Terraform (`azurerm` 4.x) and the Azure CLI.

## Cost & Safety Warning

- **Safe by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero Azure resources** and incurs **zero charges**.
- **Accelerated Networking pricing:** Per the official Microsoft Learn documentation, Azure Accelerated Networking itself has **no additional charge** across global Azure regions.
- **Billable opt-in resources:** If you set `enable_test_vm = true`, Azure will bill for the VM compute (`Standard_D2s_v5` by default) and the managed OS disk (`StandardSSD_LRS`). No Public IP is created by this lab. Always run `terraform destroy` when finished testing.
- **CLI dry-run by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly run it with `EXECUTE=1`.

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.6.0` and `hashicorp/azurerm` `~> 4.0` provider block |
| `variables.tf` | Input variables and safe-by-default `enable_*` opt-in flags |
| `main.tf` | Optional RG, VNet, Subnet, `azurerm_network_interface` (`accelerated_networking_enabled`, `ip_forwarding_enabled`), and optional Linux VM |
| `outputs.tf` | Safe-mode status summary and optional NIC/VM outputs |
| `terraform.tfvars.example` | Annotated example variable file (copy to `terraform.tfvars` to customize) |
| `cli-walkthrough.sh` | Dry-run (`EXECUTE=0`) Azure CLI script for SKU checks, NIC inspection, deallocate-and-enable flow, and guest OS verification |
| `.gitignore` | Blocks state files, secrets, keys, `terraform.tfvars`, `vm/`, and disk images |

## Quick Start (Zero-Cost Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Optional Deployment (Opt-In Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. To create only the VNet and Accelerated Networking NIC (no billable VM), set:
   ```hcl
   enable_network_foundation = true
   enable_accelerated_nic    = true
   ```
3. To also deploy the billable test VM (`Standard_D2s_v5`, Ubuntu 22.04 LTS), set `enable_test_vm = true` and supply your `ssh_public_key`.
4. Run `terraform plan`, review carefully, then `terraform apply`.
5. Run `terraform destroy` immediately after verification.

## Dry-Run Azure CLI Walkthrough

```bash
bash ./cli-walkthrough.sh
```

To execute against your active `az login` session:

```bash
EXECUTE=1 RG=rg-accelnet-lab NIC=nic-accelnet-lab-01 VM=vm-accelnet-lab-01 bash ./cli-walkthrough.sh
```

## Official Sources

- Azure Accelerated Networking Overview: https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-overview
- Manage Accelerated Networking (Portal, CLI, PowerShell): https://learn.microsoft.com/en-us/azure/virtual-network/accelerated-networking-how-to
- Create a Linux VM with Accelerated Networking (Azure CLI): https://learn.microsoft.com/en-us/azure/virtual-network/create-vm-accelerated-networking-cli
- Terraform `azurerm_network_interface` Resource: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface
- Azure VM Sizes Overview: https://learn.microsoft.com/en-us/azure/virtual-machines/sizes/overview
- Azure Networking Limits: https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits#networking-limits
