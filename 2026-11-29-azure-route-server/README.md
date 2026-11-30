# Azure Route Server Practice Lab (Terraform + Azure CLI)

Safe-by-default practice lab accompanying the Network Technician class:
**Azure Route Server Deep Dive: BGP in the Hub, ASN 65515, Branch Peering, and Route Control**

Intended public repo folder: `ccaiccie/azure-new-features/2026-11-29-azure-route-server`

## Cost & Safety Guardrails

> **Warning:** Azure Route Server bills continuously **per deployment hour** until deleted (plus the required Standard Static Public IP). Do **not** leave a Route Server deployed after testing.

This Terraform lab is **safe by default**:
- `enable_network = false`
- `enable_route_server = false`
- `enable_bgp_connection = false`

Running `terraform init`, `terraform plan`, or `terraform apply` with default variables creates **zero** Azure resources and incurs **zero** charges. You do not need to provision paid Azure resources to complete the walkthrough.

## What This Lab Covers

- Dedicated `RouteServerSubnet` sized `/26` (`10.10.1.0/26`) with no NSG and no UDR attached.
  - *Doc conflict note:* Current Microsoft Learn quickstarts require **`/26` or larger**, while the Terraform `azurerm_route_server` docs still mention `/27`. This lab follows Microsoft's current `/26` guidance.
- Standard SKU Static IPv4 Public IP required for Azure's backend management channel.
- `azurerm_route_server` with `branch_to_branch_traffic_enabled` (default `false`) and `hub_routing_preference` (`ExpressRoute` default, `VpnGateway`, or `ASPath`).
- `azurerm_route_server_bgp_connection` with input validation enforcing 16-bit non-reserved ASNs (blocking Azure-reserved `65515`, `65517`–`65520`, `8074`, `8075`, `12076`, and IANA-reserved ranges).
- Matching Azure CLI commands in [`azure-cli-walkthrough.sh`](./azure-cli-walkthrough.sh) (dry-run by default).

## Step 1: Validate & Plan Safely (Zero Cost)

```bash
cd lab
terraform init
terraform validate
terraform plan
```

With the default flags (`false`), Terraform reports **0 to add, 0 to change, 0 to destroy**.

## Step 2: Optional Opt-In Deployment (Incurs Hourly Charges)

Only if you have a sandbox subscription and plan to destroy everything right after testing:

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars to set enable_network = true, enable_route_server = true,
# and optionally enable_bgp_connection = true.
terraform plan
terraform apply
```

> Note: Azure Route Server deployment typically takes **30–60 minutes**. If deploying into a VNet that already contains an ExpressRoute or VPN gateway, Microsoft documents ~10 minutes of gateway downtime and recommends a 60-minute maintenance window.

## Step 3: Complete BGP Peering on the NVA Side

BGP peering is two-sided. After deployment, query the two Route Server instance IPs and fixed ASN (`65515`):

```bash
az network routeserver show \
  --resource-group rg-routeserver-lab \
  --name ars-hub-lab \
  --query "{asn:virtualRouterAsn, ips:virtualRouterIps, b2b:allowBranchToBranchTraffic, pref:hubRoutingPreference}"
```

On your NVA (for example, FRRouting / firewall / SD-WAN appliance), configure **multi-hop eBGP** to **both** `virtualRouterIps` with `remote-as 65515`, advertising identical prefixes to both instances for high availability.

## Step 4: Verify Route Exchange & Effective Routes

```bash
# Routes Route Server learned from the NVA
az network routeserver peering list-learned-routes \
  --name peer-nva-hub-01 \
  --routeserver ars-hub-lab \
  --resource-group rg-routeserver-lab

# Routes Route Server advertises to the NVA
az network routeserver peering list-advertised-routes \
  --name peer-nva-hub-01 \
  --routeserver ars-hub-lab \
  --resource-group rg-routeserver-lab

# Route Server effective routes (Azure CLI 2.55.0+ with virtual-wan extension)
az network vhub get-effective-routes \
  --resource-group rg-routeserver-lab \
  --name ars-hub-lab \
  --output json

# Workload VM NIC effective routes
az network nic show-effective-route-table \
  --resource-group rg-routeserver-lab \
  --name <vm-nic-name> \
  --output table
```

## Step 5: Destroy & Cleanup (Stops Billing)

### Terraform Cleanup
```bash
terraform destroy
```
Verify in the Azure portal or via CLI that no Route Server or Public IP remains:
```bash
az resource list --resource-group rg-routeserver-lab --output table
```

### Azure CLI Cleanup
```bash
az network routeserver peering delete \
  --name peer-nva-hub-01 \
  --routeserver ars-hub-lab \
  --resource-group rg-routeserver-lab --yes

az network routeserver delete \
  --name ars-hub-lab \
  --resource-group rg-routeserver-lab --yes

az group delete --name rg-routeserver-lab --yes --no-wait
```

## Official Documentation References

- [What is Azure Route Server?](https://learn.microsoft.com/en-us/azure/route-server/overview)
- [Azure Route Server FAQ](https://learn.microsoft.com/en-us/azure/route-server/route-server-faq)
- [Quickstart: Create an Azure Route Server using Azure CLI](https://learn.microsoft.com/en-us/azure/route-server/quickstart-create-route-server-cli)
- [Azure Route Server Pricing](https://azure.microsoft.com/en-us/pricing/details/route-server/)
- [Terraform `azurerm_route_server`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/route_server)
- [Terraform `azurerm_route_server_bgp_connection`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/route_server_bgp_connection)
