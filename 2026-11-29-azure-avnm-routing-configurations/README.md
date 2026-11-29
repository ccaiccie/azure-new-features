# Azure Virtual Network Manager Routing Configurations — Safe-by-Default Lab

This practice lab accompanies the **Network Technician** class on **Azure Virtual Network Manager (AVNM) Routing Configurations** (centralized User-Defined Route management).

Intended repository path: `https://github.com/ccaiccie/azure-new-features/tree/main/2026-11-29-azure-avnm-routing-configurations`

## Safety & Cost Notice

- **Safe by default:** All four feature flags (`enable_network`, `enable_network_manager`, `enable_routing_configuration`, and `enable_deploy`) default to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero** VNets, network managers, routing configurations, deployments, or route tables.
- **Deployment impact warning:** Deploying a `Routing` configuration can create AVNM-managed route tables (`ManagedOnly`) or append routes to existing subnet route tables (`UseExisting`). Never deploy into a production subscription without testing in an isolated lab subscription first.
- **Billing:** Azure Virtual Network Manager bills per hour per managed virtual network (default for newer instances) or per hour per managed subscription (legacy model) when an active configuration is deployed. Check the official Azure Virtual Network Manager pricing page and Azure Pricing Calculator for your region and agreement before enabling `enable_deploy = true`.

## Official Sources

- [Automate management of user-defined routes (UDRs) with Azure Virtual Network Manager](https://learn.microsoft.com/en-us/azure/virtual-network-manager/concept-user-defined-route)
- [Create User-Defined Routes (UDRs) in Azure Virtual Network Manager](https://learn.microsoft.com/en-us/azure/virtual-network-manager/how-to-create-user-defined-route)
- [Azure Virtual Network Manager Pricing](https://azure.microsoft.com/en-us/pricing/details/virtual-network-manager/)
- [Terraform Registry: azurerm_network_manager](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_manager)
- [Terraform Registry: azurerm_network_manager_routing_configuration](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_manager_routing_configuration)
- [Terraform Registry: azurerm_network_manager_routing_rule_collection](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_manager_routing_rule_collection)
- [Terraform Registry: azurerm_network_manager_routing_rule](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_manager_routing_rule)
- [Terraform Registry: azurerm_network_manager_deployment](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_manager_deployment)

## Lab Structure

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.5.0` and `hashicorp/azurerm >= 4.40.0` (uses `Microsoft.Network` API `2025-07-01`) |
| `variables.tf` | Feature flags (all `false` by default) and validated routing parameters |
| `main.tf` | VNets, Network Manager (`scope_accesses = ["Routing"]`), Network Group, Static Members, Routing Configuration, Rule Collection, Route Rule, and optional Routing Deployment |
| `outputs.tf` | Flag summary and resource IDs |
| `terraform.tfvars.example` | Safe-by-default variable template |
| `cli-walkthrough.sh` | Azure CLI `az network manager post-commit` and verification commands |

## Step-by-Step Usage

### 1. Initialize and verify zero-resource default

```bash
cd lab
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
```

With all flags `false`, Terraform plans `0 to add, 0 to change, 0 to destroy`.

### 2. Stage 1 — Create VNets, Network Manager, and Routing Configuration (undeployed)

In `terraform.tfvars`, set:

```hcl
enable_network               = true
enable_network_manager       = true
enable_routing_configuration = true
enable_deploy                = false
```

Run `terraform apply`. Because `enable_deploy = false`, **no routes or managed route tables are created yet**.

### 3. Stage 2 — Deploy the Routing Configuration

Option A (Terraform): set `enable_deploy = true` in `terraform.tfvars` and run `terraform apply`.

Option B (Azure CLI):

```bash
az network manager post-commit \
  --resource-group rg-avnm-routing-lab \
  --name avnm-routing-lab \
  --commit-type Routing \
  --configuration-ids "$(terraform output -raw routing_configuration_id)" \
  --target-locations westus2
```

### 4. Verify Managed Route Table Association

```bash
az network vnet subnet show \
  --resource-group rg-avnm-routing-lab \
  --vnet-name vnet-001 \
  --name snet-workload \
  --query "{subnet:name, routeTable:routeTable.id}"
```

### 5. Teardown (Required Cleanup)

Always tear down after testing so no deployment, route table, or Network Manager remains active:

1. First set `enable_deploy = false` and run `terraform apply` (or run `az network manager post-commit` with `--configuration-ids ""`) so AVNM cleanly removes deployed routes from the target region.
2. Then destroy all remaining lab resources:

```bash
terraform destroy
```

3. Verify in the Azure portal or CLI that `rg-avnm-routing-lab` and any AVNM-managed route tables are removed. If you used `UseExisting`, remember that AVNM never deletes customer-created route tables even when empty.

## Notes on `UseExisting` Mode

- Setting `route_table_usage_mode = "UseExisting"` requires Azure `Microsoft.Network` API version `2025-01-01` or later (covered by `azurerm >= 4.40.0`, which uses `2025-07-01`).
- In `UseExisting` mode, AVNM appends routes to existing subnet route tables while preserving name, tags, and resource group, and creates a route table only when none exists.

## Excluded Files

Do not commit `.terraform/`, `*.tfstate`, `*.tfstate.backup`, `terraform.tfvars`, or any credentials/secrets.
