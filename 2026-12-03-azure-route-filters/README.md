# Azure ExpressRoute Route Filters — Safe-by-Default Lab

This lab demonstrates how to plan, validate, and structure an **Azure ExpressRoute Route Filter** for **Microsoft peering** using Terraform and the Azure CLI, following the official Microsoft Learn documentation.

> **COST AND SAFETY WARNING**
> ExpressRoute circuits are expensive, and attaching a route filter to an active circuit changes live BGP prefix advertisements immediately.
> - **Terraform**: Every `enable_*` variable defaults to `false`. Running `terraform plan` or `terraform apply` with default settings creates **zero** resources and incurs **zero** cost.
> - **Azure CLI**: `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode), printing commands without executing them.
> - This lab does **not** create an ExpressRoute circuit, Microsoft peering, or public IP prefix. Do not opt in or run commands against a production circuit unless you have verified your subscription, authorization, and routing change window.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) >= 2.0.28 (only needed if you choose to run live Azure CLI commands)
- An active, provisioned, and enabled ExpressRoute circuit with Microsoft peering configured (only required if you later choose to attach a route filter in your own environment)
- Microsoft 365 authorization if you plan to include Microsoft 365 BGP communities (such as Exchange Online, SharePoint Online, or Skype for Business Online / Teams)

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `azurerm` provider version constraints |
| `variables.tf` | Input variables (`enable_resource_group` and `enable_route_filter` both default to `false`) |
| `main.tf` | Safe-by-default resource group and `azurerm_route_filter` with a single `Allow` community rule |
| `outputs.tf` | Safe summary outputs and the documented CLI attach/detach commands |
| `terraform.tfvars.example` | Example variable values (all `enable_*` flags kept `false`) |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) Azure CLI walkthrough matching the official portal/CLI docs |
| `.gitignore` | Excludes `.terraform/`, state files, `.tfvars`, secrets, and VM artifacts |

## Quickstart (Zero-Cost Dry Run)

### 1. Terraform Validation and Plan

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

If you have Azure CLI authenticated and want to preview a zero-resource plan:

```bash
terraform init
terraform plan
```

Because `enable_resource_group` and `enable_route_filter` both default to `false`, the plan will report `0 to add, 0 to change, 0 to destroy`.

### 2. Azure CLI Walkthrough (Dry Run)

```bash
bash cli-walkthrough.sh
```

By default `EXECUTE=0`, so the script only prints each documented Azure CLI step (listing service communities, creating a route filter, creating the single `Allow` rule, attaching/updating/detaching on an existing circuit's Microsoft peering, and cleaning up).

To run live commands against your own lab subscription (only after reviewing every variable and cost implication):

```bash
EXECUTE=1 RG_NAME="rg-er-routefilter-lab" LOCATION="eastus" bash cli-walkthrough.sh
```

## Official Microsoft Learn References

- Configure route filters for Microsoft peering by using the Azure portal: https://learn.microsoft.com/en-us/azure/expressroute/how-to-routefilter-portal
- ExpressRoute routing requirements (current BGP community list): https://learn.microsoft.com/en-us/azure/expressroute/expressroute-routing
- ExpressRoute circuits and peering: https://learn.microsoft.com/en-us/azure/expressroute/expressroute-circuit-peerings
- ExpressRoute prerequisites: https://learn.microsoft.com/en-us/azure/expressroute/expressroute-prerequisites
- ExpressRoute FAQ: https://learn.microsoft.com/en-us/azure/expressroute/expressroute-faqs
