# Azure Virtual Network Manager IPAM — Safe-by-Default Terraform & Azure CLI Lab

This practice lab accompanies the Network Technician lesson on **Azure Virtual Network Manager IP Address Management (IPAM)**.

## Safety & Cost Caution

- Every feature flag in `variables.tf` defaults to `false`:
  - `enable_network_manager = false`
  - `enable_ipam_pool = false`
  - `enable_child_pool = false`
  - `enable_static_cidr = false`
  - `enable_vnet_association = false`
- Running `terraform apply` with default settings creates **zero** managers, pools, static CIDRs, or VNets.
- Per Microsoft's official pricing documentation and FAQ, Azure Virtual Network Manager IPAM is billed separately from Virtual Network Manager configuration charges at an **hourly rate per active IP address**. An active IP address is an IP associated with a network interface (NIC) in a VNet associated with an IPAM pool.
- Even when you enable `enable_vnet_association = true`, this lab does **not** attach any network interfaces or virtual machines to the demo VNet, avoiding billable active IPs. Still, always run `terraform destroy` as soon as you finish testing.
- Regional availability: IPAM is generally available in regions where Azure Virtual Network Manager is available, subject to Microsoft's current documented exception list. Verify your target region against Microsoft's official how-to and products-available-by-region pages before deploying.

## Prerequisites

- Terraform >= 1.6.0 and `hashicorp/azurerm` >= 4.20.0
- Azure CLI (`az login` and `az account set --subscription "<your-subscription>"`)
- RBAC: **Network Contributor** role on the Network Manager (classic admin and legacy authorization are not supported). For delegating pool usage to other teams, assign **IPAM Pool User** (and **Network Manager Read** if users with only IPAM Pool User cannot see the pools).

## Terraform Walkthrough

1. Initialize and verify zero-change default plan:
   ```bash
   terraform init
   terraform plan
   ```
   Expected result: `No changes. Your infrastructure matches the configuration.`

2. Copy the example variables file and opt in step by step:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
   Edit `terraform.tfvars` to enable `enable_network_manager = true` and `enable_ipam_pool = true` (and optionally `enable_child_pool`, `enable_static_cidr`, `enable_vnet_association`).

3. Preview and apply:
   ```bash
   terraform plan
   terraform apply
   ```
   Notice that `azurerm_virtual_network.demo` can be deployed in `vnet_location = "westus2"` while drawing its CIDR block from an IPAM pool located in `location = "eastus"` (cross-region association).

4. Inspect outputs:
   ```bash
   terraform output
   ```

## Azure CLI Walkthrough

See `cli-walkthrough.sh` for the official Azure CLI commands covering:
- Creating a Network Manager, root IPAM pool, child IPAM pool, and static CIDR
- Cross-region VNet creation using `az network vnet create --ipam-allocations`
- Listing associated resources on a pool
- Full teardown in reverse dependency order

## Cleanup / Teardown

Always destroy all lab resources when finished so no manager, pool, static CIDR, or associated VNet remains:

```bash
terraform destroy
```

Verify zero remaining lab resources:

```bash
az group exists --name rg-avnm-ipam-lab
```

## Official Sources

- What is IP address management (IPAM) in Azure Virtual Network Manager:
  https://learn.microsoft.com/en-us/azure/virtual-network-manager/concept-ip-address-management
- Manage IP addresses with Azure Virtual Network Manager:
  https://learn.microsoft.com/en-us/azure/virtual-network-manager/how-to-manage-ip-addresses-network-manager
- Azure Virtual Network Manager Pricing:
  https://azure.microsoft.com/en-us/pricing/details/virtual-network-manager/
- Azure Virtual Network Manager FAQ:
  https://learn.microsoft.com/en-us/azure/virtual-network-manager/faq
- Terraform Registry (`azurerm_network_manager`, `azurerm_network_manager_ipam_pool`, `azurerm_network_manager_ipam_pool_static_cidr`, `azurerm_virtual_network`):
  https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs
