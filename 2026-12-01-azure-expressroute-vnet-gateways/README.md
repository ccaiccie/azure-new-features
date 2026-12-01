# Azure ExpressRoute Virtual Network Gateways — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Azure ExpressRoute Virtual Network Gateways: SKUs, Limits, and Safe Lab**.

Intended public repository path (when published):
`ccaiccie/azure-new-features/2026-12-01-azure-expressroute-vnet-gateways`

## Cost and Safety Warning

- **Do NOT create or resize a production ExpressRoute gateway from this lab.**
- **Do NOT attach this lab to a production ExpressRoute circuit or production virtual network.**
- ExpressRoute virtual network gateways and circuits can be expensive, and deploying a gateway can take **45 minutes or more**.
- Every `enable_*` flag in Terraform defaults to `false`, so `terraform apply` creates **zero billable resources** unless you explicitly opt in.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode), printing commands without executing them.

## What This Lab Demonstrates (Per Official Microsoft Learn Docs)

- Mandatory `GatewaySubnet` naming and sizing (`/27` or larger for most deployments; `/26` or larger when connecting 16 ExpressRoute circuits; `/64` or larger IPv6 range for dual-stack).
- Official ExpressRoute gateway SKU validation (`Standard`, `HighPerformance`, `UltraPerformance`, `ErGw1AZ`, `ErGw2AZ`, `ErGw3AZ`, and `ErGwScale`) — separate from Azure VPN Gateway SKUs.
- Standard Static Public IP configuration (Basic Public IP SKU is retired and unsupported; portal and PowerShell/CLI also support Microsoft-managed auto-assigned Standard Public IPs).
- Safe defaults for `remote_vnet_traffic_enabled = false` and `virtual_wan_traffic_enabled = false` (VNet-to-VNet and VNet-to-Virtual WAN traffic over ExpressRoute are disabled by default).
- FastPath eligibility visibility via outputs (`UltraPerformance`, `ErGw3AZ`, or `ErGwScale` with a minimum of 10 scale units).

## Files

- `versions.tf` — Terraform and `azurerm` provider constraints.
- `variables.tf` — Safe-by-default `enable_*` toggles and SKU validation.
- `main.tf` — Conditional resource definitions for the resource group, VNet, `GatewaySubnet`, Standard Static Public IP, and ExpressRoute virtual network gateway.
- `outputs.tf` — Non-sensitive summary outputs showing mode, SKU family, and FastPath capability.
- `terraform.tfvars.example` — Example variable values with all `enable_*` flags set to `false`.
- `cli-walkthrough.sh` — Dry-run Azure CLI walkthrough (`EXECUTE=0` by default).
- `.gitignore` — Excludes state files, `.tfvars`, secrets, keys, `vm/`, and VHDX images.

## Quick Validation (Zero Cloud Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

Run the dry-run CLI walkthrough without touching Azure:

```bash
bash cli-walkthrough.sh
```

## Official Documentation References

- About ExpressRoute virtual network gateways: https://learn.microsoft.com/en-us/azure/expressroute/expressroute-about-virtual-network-gateways
- Configure a virtual network gateway for ExpressRoute using the Azure portal: https://learn.microsoft.com/en-us/azure/expressroute/expressroute-howto-add-gateway-portal-resource-manager
- Configure a virtual network gateway for ExpressRoute using PowerShell: https://learn.microsoft.com/en-us/azure/expressroute/expressroute-howto-add-gateway-resource-manager
- Azure ExpressRoute FastPath: Features, availability, and limitations: https://learn.microsoft.com/en-us/azure/expressroute/about-fastpath
- FAQ - Azure ExpressRoute: https://learn.microsoft.com/en-us/azure/expressroute/expressroute-faqs
- About ExpressRoute scalable gateway: https://learn.microsoft.com/en-us/azure/expressroute/scalable-gateway
- About ExpressRoute Gateway Migration: https://learn.microsoft.com/en-us/azure/expressroute/gateway-migration
