# Azure Private Subnets & Default Outbound Access Retirement — Practice Lab

A safe, default-off Terraform and Azure CLI lab for practicing Azure **private subnets** (`defaultOutboundAccess = false`) and transitioning away from implicit default outbound access.

> **Cost Warning (Read Before Running)**
> - A **private subnet** is a subnet property (`defaultOutboundAccess = false`), **not** a separately billed SKU. Resource Groups, Virtual Networks, and Subnets have no hourly SKU charge.
> - **Default-off safety:** By default (`enable_nat_gateway = false`), this Terraform lab creates **only** free scaffolding (a Resource Group, a Virtual Network, and a Private Subnet). It does **not** create a NAT Gateway, Public IP, Load Balancer, or Virtual Machine unless you explicitly opt in.
> - **Billable opt-in resources:** If you set `enable_nat_gateway = true` (or run the commented NAT Gateway commands in `cli-walkthrough.sh`), Azure bills hourly until you delete the resources. Verified East US retail rates as of November 28, 2026:
>   - **Standard NAT Gateway:** ~$0.045/hour + $0.045/GB processed (Azure NAT Gateway pricing)
>   - **Standard Static IPv4 Public IP:** $0.005/hour (~$3.65/month, verified via Azure Retail Prices API)
>   - **Standard Load Balancer (for comparison):** $0.025/hour for the first 5 rules + $0.005/GB processed (Azure Load Balancer pricing)
> - Always run `terraform destroy` (or `az group delete`) when finished so billable resources never linger.

## Portal / API Default vs. Terraform `azurerm` Provider Default

Per Microsoft Learn (updated 2026-09-10):
- For the Azure ARM API version released after **March 31, 2026**, subnets in **new** virtual networks default to `defaultOutboundAccess = false` (private subnets). The Azure portal also defaults to private subnets.
- **Existing virtual networks are not modified automatically.** Both existing VMs and newly created VMs in existing non-private subnets can continue to receive default outbound IPs unless the subnet is explicitly changed to private.
- **Terraform provider difference:** In the HashiCorp `azurerm` provider (verified on `v5.15.0`, which uses `Microsoft.Network` API `2025-07-01`), `azurerm_subnet.default_outbound_access_enabled` **defaults to `true`**. If you omit it in Terraform, you get a non-private subnet! Always set `default_outbound_access_enabled = false` explicitly, as shown in `main.tf`.

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.6.0
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) (`az login`)
- An Azure subscription where you have permission to create networking resources

## Part 1: Terraform Safe Workflow (Default-Off)

1. Copy the example variables file (keep `enable_nat_gateway = false`):
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Format, initialize, and validate:
   ```bash
   terraform fmt -check
   terraform init
   terraform validate
   ```
3. Preview the plan (confirm only Resource Group, VNet, and Private Subnet are planned):
   ```bash
   terraform plan
   ```
4. Apply the free scaffolding:
   ```bash
   terraform apply
   ```
   Verify the output confirms `private_subnet_default_outbound_access_enabled = false` and `nat_gateway_enabled = false`.

5. *(Optional, billable)* To test attaching an explicit outbound method (Standard NAT Gateway + Standard Static Public IP), set `enable_nat_gateway = true` in `terraform.tfvars` and run `terraform plan` and `terraform apply`.

6. **Cleanup / Teardown (Required if you opted into billable resources):**
   ```bash
   terraform destroy
   ```

## Part 2: Azure CLI Walkthrough

See [`cli-walkthrough.sh`](./cli-walkthrough.sh) for the matching Azure CLI commands:
- Creating a private subnet with `az network vnet subnet create --default-outbound false`
- Updating an existing subnet with `az network vnet subnet update --default-outbound false`
- Checking NICs with `defaultOutboundConnectivityEnabled`
- Stopping and deallocating existing VMs (`az vm deallocate` then `az vm start`), which Microsoft Learn requires so the subnet change takes effect on existing VM NICs and clears the Azure Advisor / portal alert
- Commented opt-in NAT Gateway commands and `az group delete` cleanup

## Important Operational Reminders from Official Docs

- **Stop & Deallocate VMs:** Changing a subnet to private (or back to non-private) does **not** take effect on existing VM NICs until those VMs are **stopped and deallocated**.
- **UDR `Next hop: Internet` breaks in private subnets:** Service-tag bypass routes with next hop `Internet` fail unless an explicit outbound method is configured (Service Endpoints use `VirtualNetworkServiceEndpoint` and are unaffected).
- **OS Activation & Updates:** Services such as Windows Activation and Windows Updates require an explicit outbound method in a private subnet.
- **Same-Region Azure Storage:** VMs in a private subnet can still reach Azure Storage accounts in the same region without an explicit outbound method; use NSGs to control egress.

## Official Sources

- Default outbound access in Azure: https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access
- Outbound internet access design guide: https://learn.microsoft.com/en-us/azure/networking/design-guide/outbound-egress
- Azure CLI `az network vnet subnet`: https://learn.microsoft.com/en-us/cli/azure/network/vnet/subnet
- Azure NAT Gateway overview: https://learn.microsoft.com/en-us/azure/nat-gateway/nat-overview
- Azure Load Balancer outbound connections: https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-outbound-connections
- Terraform `azurerm_subnet` resource: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet
- Terraform `azurerm_nat_gateway` resource: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/nat_gateway
- Azure NAT Gateway pricing: https://azure.microsoft.com/en-us/pricing/details/azure-nat-gateway/
- Azure IP Addresses pricing / Retail Prices API: https://azure.microsoft.com/en-us/pricing/details/ip-addresses/
- Azure Load Balancer pricing: https://azure.microsoft.com/en-us/pricing/details/load-balancer/
