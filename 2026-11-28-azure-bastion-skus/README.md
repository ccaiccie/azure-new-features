# Azure Bastion SKUs Practice Lab (Terraform & Azure CLI)

This lab accompanies the Network Technician class on **Azure Bastion SKUs (Developer, Basic, Standard, and Premium)**.

> **COST WARNING:** Azure Bastion **Basic**, **Standard**, and **Premium** SKUs bill hourly from the moment the resource is deployed until it is deleted, regardless of active connections, and outbound data transfer after the first 5 GB per month is billed. **This lab defaults to `enable_bastion = false`**, so running `terraform apply` without changing variables will **not** create a billable Bastion host. Always run `terraform destroy` as soon as you finish practicing.

## What This Lab Creates

- **Always created (no hourly Bastion charge):**
  - Resource Group (`rg-bastion-skus-lab`)
  - Virtual Network (`vnet-bastion-lab`, `10.10.0.0/16`)
  - Workload Subnet (`snet-workload`, `10.10.1.0/24`)
- **Created only when `enable_bastion = true`:**
  - **`bastion_sku = "Developer"` (Free, select regions such as `eastus2`):**
    - `azurerm_bastion_host.developer` attached directly via `virtual_network_id` (no `AzureBastionSubnet`, no Public IP).
  - **`bastion_sku = "Basic" | "Standard" | "Premium"` (Paid hourly):**
    - `azurerm_subnet.bastion` named `AzureBastionSubnet` (`10.10.2.0/26`, meeting the `/26` or larger requirement)
    - `azurerm_public_ip.bastion` (Standard SKU, Static allocation — omitted automatically when `bastion_sku = "Premium"` and `enable_private_only = true`)
    - `azurerm_bastion_host.dedicated` with your chosen SKU, scale units (`2` to `50` on Standard/Premium, fixed `2` on Basic), and feature toggles (`tunneling_enabled`, `ip_connect_enabled`, `shareable_link_enabled`, `file_copy_enabled`, `session_recording_enabled`).

## Prerequisites

- An Azure subscription with Contributor or Owner permissions on the target scope
- [Terraform](https://developer.hashicorp.com/terraform/install) `>= 1.5.0`
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) `>= 2.62.0` (the `bastion` CLI extension installs automatically on first `az network bastion` call)

## Quick Start (Safe Default — No Bastion Deployed)

```bash
az login
az account show --query "{Name:name, SubscriptionId:id}" --output table

cd lab
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

Because `enable_bastion` defaults to `false`, this creates only the resource group, virtual network, and workload subnet.

## Opting In to Azure Bastion

Edit `terraform.tfvars` to choose one of the options below, then run `terraform plan` and `terraform apply`.

### Option 1: Free Developer SKU (Recommended for Practice)

```hcl
location       = "eastus2" # Must be a region that supports Bastion Developer
enable_bastion = true
bastion_sku    = "Developer"
```

### Option 2: Paid Standard SKU (Bills Hourly Until Destroyed)

```hcl
location              = "eastus2"
enable_bastion        = true
bastion_sku           = "Standard"
bastion_scale_units   = 2
enable_tunneling      = true
enable_ip_connect     = true
enable_shareable_link = false
enable_file_copy      = true
```

### Option 3: Paid Premium SKU — Private-Only + Session Recording (Bills Hourly Until Destroyed)

```hcl
location                 = "eastus2"
enable_bastion           = true
bastion_sku              = "Premium"
bastion_scale_units      = 2
enable_private_only      = true
enable_tunneling         = true
enable_ip_connect        = true
enable_session_recording = true
```

> **Note:** Dedicated Bastion deployments and SKU upgrades take approximately 10 minutes. Downgrading a SKU is not supported in place; Terraform will force replacement of the Bastion host if you lower `bastion_sku`.

## Verification with Azure CLI

Check provisioning state and SKU:

```bash
az network bastion show \
  --name bas-skus-lab \
  --resource-group rg-bastion-skus-lab \
  --query "{Name:name, SKU:sku.name, ProvisioningState:provisioningState, ScaleUnits:scaleUnits}" \
  --output table
```

Verify the `AzureBastionSubnet` prefix (for dedicated SKUs):

```bash
az network vnet subnet show \
  --resource-group rg-bastion-skus-lab \
  --vnet-name vnet-bastion-lab \
  --name AzureBastionSubnet \
  --query "{Name:name, Prefix:addressPrefix, State:provisioningState}" \
  --output table
```

Example native client connection (Standard or Premium with `enable_tunneling = true`, targeting a VM in the VNet or peered VNet):

```bash
# SSH via native client
az network bastion ssh \
  --name bas-skus-lab \
  --resource-group rg-bastion-skus-lab \
  --target-resource-id "<vm-resource-id>" \
  --auth-type ssh-key \
  --username "<admin-user>" \
  --ssh-key "<path-to-private-key>"

# Or IP-based SSH connection (requires enable_ip_connect = true)
az network bastion ssh \
  --name bas-skus-lab \
  --resource-group rg-bastion-skus-lab \
  --target-ip-address "10.10.1.4" \
  --auth-type ssh-key \
  --username "<admin-user>" \
  --ssh-key "<path-to-private-key>"
```

## Teardown & Cleanup (Stop All Hourly Charges)

Always destroy the lab when you are finished:

```bash
terraform destroy
```

Verify that no Bastion host or Public IP remains in the resource group:

```bash
az network bastion list --resource-group rg-bastion-skus-lab --output table
az network public-ip list --resource-group rg-bastion-skus-lab --output table
```

If you deployed anything manually outside Terraform, delete the entire resource group:

```bash
az group delete --name rg-bastion-skus-lab --yes --no-wait
```

## Official Sources

- [What is Azure Bastion?](https://learn.microsoft.com/en-us/azure/bastion/bastion-overview)
- [Choose the right Azure Bastion SKU](https://learn.microsoft.com/en-us/azure/bastion/bastion-sku-comparison)
- [Azure Bastion pricing](https://azure.microsoft.com/pricing/details/azure-bastion/)
- [About Azure Bastion configuration settings](https://learn.microsoft.com/en-us/azure/bastion/configuration-settings)
- [Configure Bastion for native client connections](https://learn.microsoft.com/en-us/azure/bastion/connect-native-client-windows)
- [Create a shareable link for Bastion](https://learn.microsoft.com/en-us/azure/bastion/shareable-link)
- [About Azure Bastion IP-based connection](https://learn.microsoft.com/en-us/azure/bastion/connect-ip-address)
- [Configure Bastion session recording](https://learn.microsoft.com/en-us/azure/bastion/session-recording)
- [Deploy Bastion as private-only](https://learn.microsoft.com/en-us/azure/bastion/private-only-deployment)
- [View or upgrade an Azure Bastion SKU](https://learn.microsoft.com/en-us/azure/bastion/upgrade-sku)
- [Terraform `azurerm_bastion_host` resource documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/bastion_host)
