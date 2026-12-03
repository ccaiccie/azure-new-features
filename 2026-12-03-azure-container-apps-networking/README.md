# Azure Container Apps Networking Safe Lab

This lab demonstrates how to structure an Azure Container Apps custom Virtual Network (VNet) deployment using Terraform and the Azure CLI, aligned with current official Microsoft Learn documentation.

## Cost and Safety First

**All resource-creation flags default to `false`.** Running `terraform init`, `terraform plan`, or `terraform apply` with the default values creates **zero** Azure resources and incurs **zero** billable charges.

Similarly, `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode), printing the exact Azure CLI commands without executing them against any Azure subscription.

Before opting in to create any resources in your own Azure subscription, review:
- [Azure Container Apps pricing](https://azure.microsoft.com/en-us/pricing/details/container-apps/)
- [Quotas for Azure Container Apps](https://learn.microsoft.com/en-us/azure/container-apps/quotas)

## Architecture Summary (Per Official Docs)

- **Environment type**: Workload profiles (default) supports Consumption and Dedicated plans, UDRs, Azure NAT Gateway egress, and private endpoints, with a minimum dedicated subnet size of `/27` (this lab uses the official custom-VNet example prefix `10.0.0.0/23` inside `10.0.0.0/16` for room to scale, delegated to `Microsoft.App/environments`).
- **Accessibility**: Configurable as `internal_load_balancer_enabled = true` (internal environment, no public endpoint, Azure internal load balancer) or `false` (external environment).
- **Optional egress and WAF**: Optional `AzureFirewallSubnet` (`/26` or larger) with a `0.0.0.0/0` UDR to Azure Firewall, and optional Application Gateway WAF subnet, both gated behind `enable_*` flags that default to `false`.

## Files

- `versions.tf` — Terraform and `azurerm` provider version constraints.
- `variables.tf` — Input variables and `enable_*` safety flags (all default `false`).
- `main.tf` — Gated resource definitions for Resource Group, VNet/Subnets (with `Microsoft.App/environments` delegation), Container Apps Environment, Container App, optional Azure Firewall + UDR, and optional Application Gateway WAF.
- `outputs.tf` — Safe outputs (returning `null` when resources are disabled).
- `terraform.tfvars.example` — Example variable overrides (still all `false` by default).
- `cli-walkthrough.sh` — Dry-run (`EXECUTE=0`) Azure CLI create and cleanup walkthrough.
- `.gitignore` — Excludes local Terraform state, provider cache, and variable secrets.

## Validation (Zero Cost, No Cloud Calls)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Official Documentation References

- [Networking in Azure Container Apps](https://learn.microsoft.com/en-us/azure/container-apps/networking)
- [Provide a virtual network to an Azure Container Apps environment](https://learn.microsoft.com/en-us/azure/container-apps/vnet-custom)
- [Ingress in Azure Container Apps](https://learn.microsoft.com/en-us/azure/container-apps/ingress-overview)
- [Control outbound traffic with user-defined routes](https://learn.microsoft.com/en-us/azure/container-apps/user-defined-routes)
- [Firewall integration](https://learn.microsoft.com/en-us/azure/container-apps/firewall-integration)
- [Protect Container Apps with WAF on Application Gateway](https://learn.microsoft.com/en-us/azure/container-apps/waf-app-gateway)
- [Use a private endpoint with a Container Apps environment](https://learn.microsoft.com/en-us/azure/container-apps/how-to-use-private-endpoint)
- [Private endpoints with DNS](https://learn.microsoft.com/en-us/azure/container-apps/private-endpoints-with-dns)
