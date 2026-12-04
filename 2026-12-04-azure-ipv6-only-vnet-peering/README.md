# Azure IPv6-Only VNet Peering (Public Preview) — Safe-by-Default Lab

> **Public Preview Notice:** Azure IPv6-only virtual network peering is in **public preview**. Per Microsoft Learn, preview features are provided without a service-level agreement (SLA) and are not recommended for production workloads. Certain capabilities may be constrained.

## What This Lab Demonstrates

Standard Azure virtual network peering exchanges both IPv4 and IPv6 routes and fails with `VnetAddressSpacesOverlap` whenever either address family overlaps. **IPv6-only VNet peering** connects two dual-stack Azure virtual networks and exchanges **only their IPv6 address spaces**, excluding IPv4 from both overlap validation and routing.

This lab models two dual-stack VNets that intentionally reuse the same RFC 1918 IPv4 space (`10.1.0.0/16`) while using unique, non-overlapping IPv6 ULA prefixes (`fd00:db8:1::/48` and `fd00:db8:2::/48`).

## Safe-by-Default Cost Protection

All deployment switches in `variables.tf` default to `false`:

- `enable_resource_group = false`
- `enable_vnets = false`
- `enable_ipv6_only_peering = false`
- `enable_test_vms = false`

Running `terraform apply` with default values creates **zero resources** and incurs **zero Azure charges**. Likewise, `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode) and prints commands without calling Azure.

## Prerequisites (Before Opting In)

1. Both participating VNets must be **dual-stack** (IPv4 + at least one IPv6 address prefix).
2. IPv6 address spaces must **not** overlap. IPv4 address spaces may overlap.
3. Both peering directions must use the **same mode** (`--enable-only-ipv6 true` / `-EnableOnlyIPv6Peering $true` / `only_ipv6_peering_enabled = true`).
4. Register the preview feature `AllowVnetIPv6OnlyPeering` under `Microsoft.Network` in **every subscription** containing a participating VNet, and wait until `properties.state` reports `Registered`:

```bash
az account set --subscription "<subscription-id>"
az feature register --namespace Microsoft.Network --name AllowVnetIPv6OnlyPeering
az provider register --namespace Microsoft.Network
az feature show --namespace Microsoft.Network --name AllowVnetIPv6OnlyPeering --query properties.state --output tsv
```

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.6.0` and `hashicorp/azurerm` (`>= 4.0.0`, which supports `only_ipv6_peering_enabled`). |
| `variables.tf` | All `enable_*` safety flags (default `false`) and overlapping IPv4 / unique IPv6 CIDRs. |
| `main.tf` | Optional resource group, two dual-stack VNets, bidirectional IPv6-only peerings, and optional test VMs. |
| `outputs.tf` | Safety flag summary and created VNet/peering outputs. |
| `terraform.tfvars.example` | Template for opting in selectively in a non-production subscription. |
| `cli-walkthrough.sh` | Official Azure CLI and PowerShell walkthrough (dry-run by default with `EXECUTE=0`). |
| `.gitignore` | Excludes `.terraform/`, state files, `terraform.tfvars`, keys, and VM images. |

## Quick Validation (Zero Cloud Resources)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Validating Connectivity (Without Ping)

After opting in and deploying test VMs in a non-production subscription:

1. Confirm peering state and mode on both directions:
   ```bash
   az network vnet peering show \
     --subscription "<subscription-id>" \
     --resource-group "rg-ipv6-peering-lab" \
     --vnet-name "vnet-contoso-east" \
     --name "vnet-contoso-east-to-vnet-acquired-east" \
     --query "{peeringState:peeringState, enableOnlyIpv6:enableOnlyIpv6}" \
     --output table
   ```
   Both directions must report `peeringState: Connected` and `enableOnlyIpv6: true`.
2. Test a **listening TCP port over IPv6** (for example TCP 3389 on Windows or TCP 22 on Linux):
   ```powershell
   Test-NetConnection fd00:db8:1:1::4 -Port 3389
   ```
   - Do **not** rely on `ping` or ICMPv6 echo requests, which Windows blocks by default.
   - Be careful with IPv4 tests (`Test-NetConnection 10.1.1.4 -Port 3389`): when IPv4 ranges overlap, an IPv4 test can reach a **local** resource in the same VNet rather than the remote VNet.

## Official Error Codes

| Error Code | Cause | Resolution |
| --- | --- | --- |
| `VNetDoesNotHaveIPv6AddressPrefix` | One or both VNets lack an IPv6 prefix. | Add a valid IPv6 prefix to both VNets and retry. |
| `EnableOnlyIPv6PeeringFlagMismatch` | The two directions use different modes (missing value defaults to `false`). | Configure both directions with the same IPv6-only setting. |
| `ChangingIPv6OnlyFlagNotAllowed` | Attempted to switch an existing peering between standard and IPv6-only. | Delete both directions and recreate them in the desired mode. |
| `VnetAddressSpacesOverlap` | Attempted a standard peering across overlapping address spaces. | Use IPv6-only peering (with unique IPv6 prefixes) or fix the overlap. |

## Preview Limitations

- Does **not** currently support connectivity through **Azure VPN Gateway**, **Azure Virtual WAN**, or **Azure Route Server**.
- Mode cannot be changed after creation; delete and recreate both peering directions to switch modes.
- Both directions must use the same IPv6-only setting.

## Official Microsoft Sources

- [Configure IPv6-only virtual network peering](https://learn.microsoft.com/en-us/azure/virtual-network/configure-ipv6-only-vnet-peering)
- [Connect VNets with Overlapping IPv4 Address Spaces: IPv6-Only VNet Peering, a Step-by-Step Guide (Azure Networking Blog)](https://techcommunity.microsoft.com/blog/azurenetworkingblog/connect-vnets-with-overlapping-ipv4-address-spaces-ipv6-only-vnet-peering-a-step/4577961)
- [Virtual network peering overview](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-peering-overview)
- [Create, change, or delete a virtual network peering](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-manage-peering)
- [IPv6 for Azure virtual networks overview](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/ipv6-overview)
- [Set up preview features in an Azure subscription](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/preview-features)
- [Azure CLI: az network vnet peering](https://learn.microsoft.com/en-us/cli/azure/network/vnet/peering?view=azure-cli-latest)
- [Azure PowerShell: Add-AzVirtualNetworkPeering](https://learn.microsoft.com/en-us/powershell/module/az.network/add-azvirtualnetworkpeering?view=azps-17.1.0)
