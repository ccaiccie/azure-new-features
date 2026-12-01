# Azure Bastion Shareable Links — Safe-by-Default Lab

This lab demonstrates how to plan, provision, and validate **Azure Bastion Shareable Links** using Terraform and the Azure CLI, strictly following the official Microsoft Learn documentation.

> **Cost & Safety Warning**
> - **Do NOT enable shareable links on a production Azure Bastion host from this lab.**
> - **Do NOT create or target a production virtual machine from this lab.**
> - Per the official Azure Bastion documentation, Azure Bastion pricing combines hourly SKU charges with outbound data transfer costs, and billing starts from the moment Bastion is deployed, regardless of usage.
> - **Safe-by-default:** Every `enable_*` variable in Terraform defaults to `false`, so `terraform plan` and `terraform apply` create **zero billable resources** unless you explicitly opt in. Likewise, `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode) and only prints commands until you set `EXECUTE=1`.

## Official Documentation References

- [Create a shareable link for Bastion](https://learn.microsoft.com/en-us/azure/bastion/shareable-link)
- [What is Azure Bastion?](https://learn.microsoft.com/en-us/azure/bastion/bastion-overview)
- [About Bastion configuration settings](https://learn.microsoft.com/en-us/azure/bastion/configuration-settings)
- [Troubleshoot shareable links problems in Azure Bastion](https://learn.microsoft.com/en-us/troubleshoot/azure/bastion/troubleshoot-shareable-links-problems)
- [Azure CLI: az network bastion](https://learn.microsoft.com/en-us/cli/azure/network/bastion?view=azure-cli-latest)

## What This Lab Covers

1. **Zero-cost validation by default** (`enable_lab_network = false`, `enable_bastion_host = false`, `enable_shareable_links = false`, `enable_demo_vm = false`).
2. **Optional isolated lab network**: Resource Group, Virtual Network, dedicated `AzureBastionSubnet` (`/26`), and a private `workload-subnet` (`/24`) with no public IP on the optional test VM.
3. **Optional Azure Bastion Standard host**: Configured with `sku = "Standard"` (the minimum SKU required by official docs for Shareable Links; `Premium` also supports it, while `Developer` and `Basic` do not) and `shareable_link_enabled` gated behind `enable_shareable_links`.
4. **Optional isolated test Linux VM**: Private-IP-only VM using an SSH public key (never a hardcoded password), intended strictly for isolated lab testing.
5. **Dry-run Azure CLI walkthrough (`cli-walkthrough.sh`)**: Shows how to verify Bastion SKU and shareable-link state, enable `--shareable-link`, invoke the documented `Microsoft.Network/bastionHosts` shareable-link actions, revoke links, and tear down the lab resource group.

## Quick Start (Zero Cost Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To inspect the Azure CLI commands without changing anything in Azure:

```bash
bash ./cli-walkthrough.sh
```

## Optional Opt-In Deployment (Sandbox Subscription Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` (ignored by `.gitignore`).
2. Review the cost warning and set only the `enable_*` flags you want in a non-production sandbox subscription.
3. Supply your own SSH public key in `admin_ssh_public_key` if you opt in to `enable_demo_vm = true`.
4. Run `terraform init`, `terraform plan`, and `terraform apply`.
5. When finished, run `terraform destroy` immediately so hourly Bastion billing stops.

## Security Checklist Before Creating Any Shareable Link

- Never email or post unrevoked shareable links in public channels; anyone with the link reaches the Bastion sign-in page for that target resource.
- Always set an **Expiration** date and time when creating a shareable link in the portal.
- Shareable links do **not** contain VM credentials; send the VM username/password or SSH private key through a separate secure channel.
- Delete links immediately after the guest or vendor finishes their task, and audit RBAC permissions under `Microsoft.Network/bastionHosts/*ShareableLinks/action`.
