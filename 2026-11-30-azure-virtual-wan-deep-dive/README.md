# Azure Virtual WAN Safe-by-Default Terraform Lab

Companion practice lab for **Azure Virtual WAN Deep Dive: Hubs, Routing Intent, and Secured Hubs** on the Network Technician YouTube channel.

## Safety & Cost Warning

> **IMPORTANT:** Azure Virtual WAN hubs, routing infrastructure units, gateway scale units, connections, and Secured Virtual Hub Azure Firewalls **bill continuously per deployment hour until deleted** — even when no traffic is flowing and even when a hub has zero gateways attached.

This lab is **safe by default**:

- `enable_virtual_wan = false`
- `enable_hub = false`
- `enable_spoke_connection = false`
- `enable_custom_route_table = false`
- `enable_routing_intent = false`

Running `terraform plan` or `terraform apply` with the default values creates **0 Azure resources** and incurs **\$0.00**. You do **not** need to provision paid Azure resources to study and validate the Terraform configuration.

## What This Lab Demonstrates

1. `azurerm_virtual_wan` — The global Virtual WAN container (`Standard` vs. `Basic` type; note that `Basic` can upgrade to `Standard`, but `Standard` cannot downgrade to `Basic`).
2. `azurerm_virtual_hub` — A regional Microsoft-managed hub (`10.200.0.0/23` default; use `/22` or larger when deploying Azure Firewall into the hub; address prefix cannot be modified after creation).
3. `azurerm_virtual_hub_connection` — Connects a spoke VNet (`10.201.0.0/16`) to the hub with explicit `routing` association and propagation settings.
4. `azurerm_virtual_hub_route_table` — A custom hub route table (`rt-isolated-spokes`) with the `isolated-spokes` label, demonstrating explicit control.
5. `azurerm_virtual_hub_routing_intent` — Flagged policy-driven Routing Intent (`Internet` and `PrivateTraffic` policies pointing at a hub firewall or eligible NVA), mutually exclusive with custom route tables on the same hub per Microsoft documentation.

## Zero-Cost Dry-Run Walkthrough

You can validate the entire configuration locally without creating any billable Azure resources:

```bash
cd lab
terraform init -backend=false
terraform fmt -check
terraform validate
```

If you are authenticated to an Azure subscription (`az login`), you can also verify the default zero-resource plan:

```bash
terraform init
terraform plan
# Expected output: No changes. Your infrastructure matches the configuration. (0 to add)
```

## Optional Paid Lab Deployment (Opt-In Only)

Only opt in if you have an authorized Azure sandbox subscription and plan to destroy immediately after verifying effective routes:

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Edit `terraform.tfvars` to set `enable_virtual_wan = true`, `enable_hub = true`, `enable_spoke_connection = true`, and choose **either** `enable_custom_route_table = true` **or** `enable_routing_intent = true` (not both — Routing Intent cannot coexist with custom route tables on the same hub).
3. Review the plan carefully before applying:
   ```bash
   terraform plan
   terraform apply
   ```
4. Verify effective routes on the hub route table (Azure Portal -> Virtual Hub -> Routing -> Effective routes) and on a workload NIC in `vnet-spoke-app-eastus` before and after routing changes.

## Destroy & Cleanup Guidance

Always tear down every lab resource as soon as you finish testing so hourly hub and gateway billing stops:

```bash
terraform destroy
```

After `terraform destroy` completes:

1. Verify the resource group is gone or empty in the Azure Portal (`rg-vwan-lab-eastus`) or with Azure CLI:
   ```bash
   az resource list --resource-group rg-vwan-lab-eastus --output table
   ```
2. Confirm no Virtual WAN hubs, VPN/ExpressRoute gateways, or Azure Firewalls remain running in your subscription.
3. Never commit `terraform.tfvars`, `.terraform/`, or `*.tfstate` files to Git.

## Official Documentation References

- [Azure Virtual WAN Overview](https://learn.microsoft.com/azure/virtual-wan/virtual-wan-about)
- [About Virtual Hub Routing](https://learn.microsoft.com/azure/virtual-wan/about-virtual-hub-routing)
- [Virtual WAN Hub Routing Intent and Routing Policies](https://learn.microsoft.com/azure/virtual-wan/how-to-routing-policies)
- [What Is a Secured Virtual Hub?](https://learn.microsoft.com/azure/firewall-manager/secured-virtual-hub)
- [Azure Virtual WAN Pricing](https://azure.microsoft.com/pricing/details/virtual-wan/)
- [Terraform azurerm Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
