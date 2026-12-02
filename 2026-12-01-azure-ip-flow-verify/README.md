# Azure Network Watcher IP Flow Verify — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Azure Network Watcher IP flow verify**. It provides a safe-by-default Terraform configuration and an Azure CLI walkthrough script (`cli-walkthrough.sh`) so you can inspect how IP flow verify evaluates Network Security Group (NSG) rules and Azure Virtual Network Manager admin rules against a VM network interface.

## Cost and Safety Warning

- **Do not point this lab at a production subscription** or modify production Network Security Group rules.
- **Safe by default:** Every `enable_*` Terraform variable defaults to `false`, so `terraform apply` creates **zero billable resources** until you explicitly opt in.
- **`cli-walkthrough.sh` defaults to `EXECUTE=0`** (dry-run mode), printing each Azure CLI command without executing anything against Azure.
- Creating an Azure Virtual Machine incurs compute and managed disk charges in your subscription. Always run `terraform destroy` or delete the lab resource group when finished.

## Lab Files

- `versions.tf` — Terraform and AzureRM provider version constraints.
- `variables.tf` — Opt-in feature flags (all `false` by default) and lab naming/addressing inputs.
- `main.tf` — Optional resource group, VNet, subnet, NSG, custom rule, NIC (no public IP), Linux VM, and optional Network Watcher resource.
- `outputs.tf` — Safe outputs (resource names and private IP when opted in).
- `terraform.tfvars.example` — Sample variable values (copy to `terraform.tfvars` only if you want to opt in).
- `cli-walkthrough.sh` — Dry-run-by-default Azure CLI script demonstrating `az network watcher test-ip-flow` and `az network nic list-effective-nsg`.
- `.gitignore` — Excludes Terraform state, variable files with secrets, SSH keys, and VM images.

## Quick Start (Zero-Cost Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To preview the CLI commands without touching Azure:

```bash
bash cli-walkthrough.sh
```

## Opt-In Deployment (Sandbox Subscription Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` and set `enable_lab_network = true` and `enable_lab_vm = true` (plus your own SSH public key in `admin_ssh_public_key`).
2. Authenticate with `az login` targeting a non-production sandbox subscription.
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Run the CLI walkthrough in live mode against your sandbox lab:

```bash
EXECUTE=1 RG_NAME="rg-ipflow-lab" VM_NAME="vm-ipflow-lab" NIC_NAME="nic-ipflow-lab" LOCAL_IP="10.0.0.4" bash cli-walkthrough.sh
```

5. Clean up immediately when finished:

```bash
terraform destroy
```

## Official Microsoft Learn References

- [IP Flow Verify Overview](https://learn.microsoft.com/en-us/azure/network-watcher/ip-flow-verify-overview)
- [Quickstart: Diagnose a VM Traffic Filter Problem (Azure Portal)](https://learn.microsoft.com/en-us/azure/network-watcher/diagnose-vm-network-traffic-filtering-problem)
- [Quickstart: Diagnose a VM Traffic Filter Problem (Azure CLI)](https://learn.microsoft.com/en-us/azure/network-watcher/diagnose-vm-network-traffic-filtering-problem-cli)
- [Azure Network Watcher Overview](https://learn.microsoft.com/en-us/azure/network-watcher/network-watcher-overview)
- [Azure Network Security Groups Overview](https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview)
- [Next Hop Overview (sibling diagnostic)](https://learn.microsoft.com/en-us/azure/network-watcher/next-hop-overview)
