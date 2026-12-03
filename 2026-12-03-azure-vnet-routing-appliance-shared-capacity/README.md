# Azure Virtual Network Routing Appliance Shared Capacity (Public Preview) — Safe-by-Default Lab

This lab demonstrates how to plan, validate, and optionally deploy **Shared Capacity for Azure Virtual Network Routing Appliances (Public Preview, announced December 2, 2026 — Azure Update 582395)** using **Terraform (AzAPI provider)**, **Azure CLI**, and **Azure PowerShell**.

> **Cost & Public Preview Warning**
> - **All `enable_*` Terraform flags default to `false`**, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run). Running `terraform apply` with default settings creates **zero billable resources**.
> - Opting in to deploy a **200-Gbps capacity provider** and one or more consumer appliances, virtual networks, or peerings **can be costly**.
> - Shared capacity is in **Public Preview**: behavior, limits, and regional eligibility can change. Confirm feature registration, region eligibility, and subscription quota before enabling any deployment flag.
> - Even when appliances are enabled, this lab does **not** deploy test VMs or public IP addresses.

---

## Key Official Rules Demonstrated

1. **Dedicated subnet name**: Every routing appliance (standalone, provider, or consumer) must be deployed into a dedicated subnet named `VirtualNetworkApplianceSubnet`.
2. **AzAPI provider required for Terraform**: The `azurerm` provider does not currently support `Microsoft.Network/virtualNetworkAppliances`. This lab uses the `azapi` provider with API version `2026-03-01`.
3. **200-Gbps provider only**: For shared capacity, only the **200-Gbps** provider tier is supported, with up to **31 consumers per provider** and **2 providers per subscription per Azure region**.
4. **`bandwidthInGbps = 0` selects shared capacity**: Setting bandwidth to `0` on a consumer selects shared capacity from the referenced provider—it **does not disable traffic forwarding**.
5. **Capacity sharing is NOT a data-plane hop**: Associating a consumer with a provider only determines where the consumer obtains capacity. Consumer traffic does **not** pass through the provider as an additional routing hop. Configure UDRs, peerings, and NSGs separately so each VNet routes to its **own** appliance's private IP.
6. **Default quota**: Each subscription allows up to **2 routing appliances per region** by default. The minimum opted-in topology (`enable_base_network = true` + `enable_shared_capacity_pool = true`) deploys **1 provider + 1 consumer = 2 appliances**, staying inside the default quota. Adding a second consumer (`enable_extra_consumer = true`) requires submitting the **Azure Virtual Network Routing Appliance Limit Increase Request Form** first.
7. **Deletion order**: Stop required traffic and delete **all dependent consumers** before deleting the provider.

---

## Prerequisites (Before Opting In)

- Register the preview feature and resource provider in your subscription:
  - Feature: `Microsoft.Network/AllowVirtualNetworkApplianceCapacityProvider`
  - Resource provider: `Microsoft.Network`
- Confirm regional and subscription eligibility for shared capacity. Standalone GA availability in a region does **not** establish capacity-provider feature availability.
- Use a supported Azure CLI version (supports `az network virtual-network-appliance create --capacity-provider`) or `Az.Network` PowerShell module (supports `New-AzVirtualNetworkAppliance -CapacityProviderId`).
- Note that bandwidth **cannot be changed in place** (delete and redeploy to change bandwidth), and placing a routing appliance behind an **internal load balancer (ILB) is not supported** (it provides built-in high availability and availability-zone resilience by default).

### Standalone GA Supported Regions (per Microsoft Learn, Nov 24, 2026)

Australia East, Brazil South, Brazil Southeast, Central India, Central US, East Asia, East US, East US 2, Germany West Central, North Central US, North Europe, South Central US, South India, Southeast Asia, Spain Central, Sweden Central, UK South, West Central US, West Europe, West US, West US 2, West US 3.

*(Availability of standalone routing appliances in these regions does not establish availability of the capacity-provider feature.)*

---

## Safe-by-Default Terraform Usage

Validate without creating anything:

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To inspect a zero-resource plan (requires Azure CLI auth if you run `terraform plan`):

```bash
terraform init
terraform plan
```

To opt in intentionally (billable; 1 provider + 1 consumer = 2 appliances):

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: set enable_base_network = true and enable_shared_capacity_pool = true
terraform plan
terraform apply
```

Clean up everything when finished (Terraform deletes consumers before the provider automatically via `depends_on`):

```bash
terraform destroy
```

---

## Azure CLI Walkthrough (Dry-Run by Default)

```bash
chmod +x cli-walkthrough.sh
./cli-walkthrough.sh            # Dry-run (EXECUTE=0): prints commands only
# EXECUTE=1 ./cli-walkthrough.sh  # Live execution (opt-in, billable)
```

> **Important CLI syntax note**: Pass `--capacity-provider "id=$providerId"` as an object containing `id`. Do **not** pass a bare resource ID string.

---

## Azure PowerShell Reference (Official Cmdlets)

```powershell
Import-Module Az.Network -ErrorAction Stop
$rg = "test-rg"
$location = "eastus"

$providerVnet   = Get-AzVirtualNetwork -Name "provider-vnet" -ResourceGroupName $rg -ErrorAction Stop
$providerSubnet = Get-AzVirtualNetworkSubnetConfig -Name "VirtualNetworkApplianceSubnet" -VirtualNetwork $providerVnet -ErrorAction Stop
$consumerVnet   = Get-AzVirtualNetwork -Name "consumer-vnet" -ResourceGroupName $rg -ErrorAction Stop
$consumerSubnet = Get-AzVirtualNetworkSubnetConfig -Name "VirtualNetworkApplianceSubnet" -VirtualNetwork $consumerVnet -ErrorAction Stop

# 1. Create 200-Gbps provider and wait for provisioning to succeed
$provider = New-AzVirtualNetworkAppliance `
  -Name "provider-vna" `
  -ResourceGroupName $rg `
  -Location $location `
  -SubnetId $providerSubnet.Id `
  -Bandwidth "200" `
  -ErrorAction Stop

# 2. Create consumer with Bandwidth "0" and -CapacityProviderId
$consumer = New-AzVirtualNetworkAppliance `
  -Name "consumer-vna" `
  -ResourceGroupName $rg `
  -Location $location `
  -SubnetId $consumerSubnet.Id `
  -Bandwidth "0" `
  -CapacityProviderId $provider.Id `
  -ErrorAction Stop

# 3. Verify saved consumer
Get-AzVirtualNetworkAppliance -Name "consumer-vna" -ResourceGroupName $rg -ErrorAction Stop | ConvertTo-Json -Depth 10

# 4. Cleanup (ALWAYS delete consumer before provider; stop required traffic first)
Remove-AzVirtualNetworkAppliance -Name "consumer-vna" -ResourceGroupName $rg -Force -ErrorAction Stop
Remove-AzVirtualNetworkAppliance -Name "provider-vna" -ResourceGroupName $rg -Force -ErrorAction Stop
```

---

## Official Sources

- Overview of Azure Virtual Network routing appliances: https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-routing-appliance-overview
- Create an Azure Virtual Network routing appliance (includes Configure routing appliance shared capacity): https://learn.microsoft.com/en-us/azure/virtual-network/how-to-create-virtual-network-routing-appliance
- New-AzVirtualNetworkAppliance (PowerShell): https://learn.microsoft.com/en-us/powershell/module/az.network/new-azvirtualnetworkappliance
- az network virtual-network-appliance (Azure CLI): https://learn.microsoft.com/en-us/cli/azure/network/virtual-network-appliance
- Microsoft.Network/virtualNetworkAppliances template reference: https://learn.microsoft.com/en-us/azure/templates/microsoft.network/virtualnetworkappliances
- Azure Update 582395 (Public Preview announcement, Dec 2, 2026): https://azure.microsoft.com/en-us/updates?id=582395
