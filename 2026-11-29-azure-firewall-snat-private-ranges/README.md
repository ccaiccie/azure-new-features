# Azure Firewall SNAT Private IP Address Ranges — Safe-by-Default Lab

Intended public repository folder (once published): `ccaiccie/azure-new-features/2026-11-29-azure-firewall-snat-private-ranges`

## What This Lab Covers

This lab accompanies the Network Technician lecture on **Azure Firewall SNAT private IP address ranges** and demonstrates how to configure and verify SNAT private-range rules safely using Terraform (`azurerm_firewall_policy`), Azure CLI, Azure PowerShell, and the Azure Portal:

1. **Official default SNAT behavior**:
   - Outbound traffic to public IP addresses is SNATed by Azure Firewall.
   - By default, **network rules** do **not** SNAT traffic whose destination is in **IANA RFC 1918** (`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`) or **IANA RFC 6598** (`100.64.0.0/10`).
   - **Application rules** always SNAT through a transparent proxy regardless of the destination IP address. Private IP range configuration applies to **network rules only**.
2. **Custom ranges, special values, and `IANAPrivateRanges`**:
   - Add individual addresses (`x.x.x.x`) or prefixes (`x.x.x.x/24`) when your organization uses registered public IP space internally.
   - `0.0.0.0/0` = **never SNAT** network-rule traffic (with this setting, Azure Firewall cannot route traffic directly to the Internet).
   - `255.255.255.255/32` = **always SNAT** network-rule traffic regardless of destination.
   - **Caution**: When configuring custom ranges, include the `IANAPrivateRanges` token if you want to retain the default IANA RFC 1918 ranges alongside your custom prefixes.
3. **Auto-learn SNAT routes**:
   - Learns registered and private ranges every **30 minutes** and treats learned prefixes as internal (no SNAT).
   - Supported on both VNet and secured virtual hub (vHub) deployments.
   - **Official prerequisite**: Azure Firewall must be associated with **Azure Route Server** (deploy Azure Route Server in the same VNet for VNet deployments; in secured vHub deployments, Route Server is already deployed and associated by default).
   - Verify learned prefixes using `Get-AzFirewallLearnedIpPrefix` (Azure PowerShell) or the **Learned SNAT IP Prefixes** view in the Azure Portal.
4. **Firewall Policy vs. Classic rules**:
   - Per the official documentation table, Azure Portal and ARM templates support both Firewall Policy and Classic rules, whereas the documented PowerShell and Azure CLI `snat-private-range` commands target Classic rules on the firewall.
   - When a firewall is associated with a **Firewall Policy**, configure SNAT on the **Firewall Policy** (`private_ip_ranges` and `auto_learn_private_ranges_enabled` in `azurerm_firewall_policy`), **not** via `AdditionalProperties` / `PrivateRange` on the firewall (which is ignored on policy-associated firewalls).

## Cost & Safety Warning

- **Safe by default**: Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero** Azure resources.
- If you opt in to `enable_azure_firewall = true` or `enable_route_server = true`, Azure bills those resources hourly (and Azure Firewall also bills per GB processed). Always check the official pricing pages before opting in and run `terraform destroy` as soon as you finish testing:
  - Azure Firewall pricing: https://azure.microsoft.com/en-us/pricing/details/azure-firewall/
  - Azure Firewall Manager / Policy pricing: https://azure.microsoft.com/en-us/pricing/details/firewall-manager/
  - Azure Route Server pricing: https://azure.microsoft.com/en-us/pricing/details/route-server/

## Files

- `versions.tf` — Terraform >= 1.5.0 and `hashicorp/azurerm` ~> 4.0 provider block.
- `variables.tf` — Safe-by-default flags (`enable_resource_group`, `enable_firewall_policy`, `enable_hub_network`, `enable_azure_firewall`, `enable_route_server` all `false`) and SNAT policy variables.
- `main.tf` — Optional `azurerm_firewall_policy` (`private_ip_ranges`, `auto_learn_private_ranges_enabled`), optional hub VNet (`AzureFirewallSubnet`, `RouteServerSubnet`), optional `azurerm_firewall` (no `private_ip_ranges` on the firewall itself), and optional `azurerm_route_server`.
- `outputs.tf` — Summary of enabled flags and active policy SNAT configuration.
- `terraform.tfvars.example` — Annotated examples for custom ranges with `IANAPrivateRanges`, `0.0.0.0/0`, `255.255.255.255/32`, and auto-learn.
- `cli-walkthrough.sh` — Safe dry-run (`EXECUTE=false` by default) Azure CLI and PowerShell verification reference.

## Quick Local Validation (Zero Azure Resources Created)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Optional Opt-In Deployment & Teardown

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Flip only the flags you explicitly want to deploy (for example, `enable_resource_group = true` and `enable_firewall_policy = true` for a policy-only check without deploying an hourly Azure Firewall or Route Server).
3. Run `terraform init` and `terraform plan` to review every resource before `terraform apply`.
4. Run `bash cli-walkthrough.sh` (dry run) or `EXECUTE=true bash cli-walkthrough.sh` (read-only inspection).
5. When finished, run `terraform destroy` to clean up all lab resources.

## Official Sources

- Azure Firewall SNAT private IP address ranges: https://learn.microsoft.com/en-us/azure/firewall/snat-private-range
- Azure Firewall FAQ: https://learn.microsoft.com/en-us/azure/firewall/firewall-faq
- Terraform `azurerm_firewall_policy` resource: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy
- Azure Firewall pricing: https://azure.microsoft.com/en-us/pricing/details/azure-firewall/
- Azure Firewall Manager pricing: https://azure.microsoft.com/en-us/pricing/details/firewall-manager/
- Azure Route Server pricing: https://azure.microsoft.com/en-us/pricing/details/route-server/
