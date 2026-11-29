# Azure Application Gateway Private Link — Practice Lab

> **COST WARNING:** Azure Application Gateway v2 (`Standard_v2` / `WAF_v2`), Standard Public IP addresses, and Azure Private Endpoints bill until they are deleted, per the official Azure pricing pages (partial hours are billed as full hours).
>
> **Safe-by-default:** In this Terraform lab, `enable_application_gateway` and `enable_private_endpoint` default to `false`. Running `terraform apply` with default variables creates **zero billable Application Gateway or Private Endpoint resources** (only the zero-cost Resource Group, Virtual Networks, Subnets, and NSG scaffolding). Always run `terraform destroy` as soon as you finish testing.

## What This Lab Covers

- **Dedicated Private Link subnet** (`snet-appgw-privatelink`) separate from the Application Gateway subnet (`snet-appgw`), with `private_link_service_network_policies_enabled = false`.
- **Application Gateway v2 Private Link configuration** using **Dynamic** IP allocation (static allocation is not supported by Azure) associated with a frontend IP that has an active HTTP listener.
- **Consumer Private Endpoint** in a separate VNet (no VNet peering required) targeting the Application Gateway Resource ID (no Alias property) with `subresource_names = ["appGwPublicFrontendIp"]`.
- **Auto-approve vs. manual approval** toggle (`is_manual_connection`).
- **Optional public inbound block** (`block_public_inbound = true`) via NSG on `snet-appgw` while preserving required Azure `GatewayManager` (`65200-65535`) and `AzureLoadBalancer` inbound management traffic.
- **Azure CLI equivalent** in [cli-walkthrough.sh](cli-walkthrough.sh).

## Official Sources

- Application Gateway Private Link overview: https://learn.microsoft.com/en-us/azure/application-gateway/private-link
- Configure Azure Application Gateway Private Link: https://learn.microsoft.com/en-us/azure/application-gateway/private-link-configure
- Application Gateway infrastructure configuration: https://learn.microsoft.com/en-us/azure/application-gateway/configuration-infrastructure
- Application Gateway pricing: https://azure.microsoft.com/en-us/pricing/details/application-gateway/
- Azure Private Link pricing: https://azure.microsoft.com/en-us/pricing/details/private-link/
- HashiCorp `azurerm_application_gateway`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_gateway
- HashiCorp `azurerm_subnet`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet
- HashiCorp `azurerm_private_endpoint`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint

## Prerequisites

- Terraform >= 1.5
- Azure CLI (`az login` and `az account set --subscription "<your-sub>"`)
- An Azure subscription with permissions to create Virtual Networks, Subnets, NSGs, Application Gateway v2, and Private Endpoints

## Quick Start (Safe-by-Default Terraform)

1. Copy the example variables file:

```bash
cp terraform.tfvars.example terraform.tfvars
```

2. Initialize and plan with the safe defaults (`enable_application_gateway = false`, `enable_private_endpoint = false`):

```bash
terraform init
terraform plan
terraform apply
```

This deploys only the zero-cost Resource Group, Provider VNet, Consumer VNet, Subnets (with Private Link Service Network Policies disabled on `snet-appgw-privatelink`), and Application Gateway NSG.

3. When you are ready to test billable resources, edit `terraform.tfvars`:

```hcl
enable_application_gateway = true
enable_private_endpoint    = true
```

Then apply:

```bash
terraform plan
terraform apply
```

> **Note on combined name length:** The combined length of the Application Gateway name and the Private Link configuration name must not exceed **70 characters**. Keep `prefix` short (24 characters or fewer).

> **Note on DNS:** Creating a Private Endpoint for Application Gateway does **not** automatically create a `*.privatelink` DNS record or Private DNS zone. Add an `A` record pointing your application hostname to the Private Endpoint private IP (`terraform output private_endpoint_ip`) in your existing private or custom DNS zone.

> **Note on idle timeout:** Application Gateway Private Link has an idle timeout of approximately **5 minutes (300 seconds)**. Configure clients with TCP keepalive intervals of less than 300 seconds.

## Verification

1. Check Terraform outputs:

```bash
terraform output
```

2. Verify the Private Link configuration on the gateway:

```bash
az network application-gateway private-link list \
  --resource-group "$(terraform output -raw resource_group_name)" \
  --gateway-name "ntlab-agwpl-appgw" \
  --output table
```

3. Verify the Private Endpoint connection state is `Approved`:

```bash
az network private-endpoint-connection list \
  --id "$(terraform output -raw application_gateway_id)" \
  --output table
```

4. From a client VM in the consumer VNet, test HTTP reachability to the Private Endpoint IP with the configured `Host` header (or DNS record), and confirm backend access logs show `LinkId` and backend HTTP headers include `X-Azure-PrivateEndpoint-ID` (decimal `linkIdentifier` for Layer 7 HTTP/HTTPS traffic).

## Teardown / Destroy Everything

Delete all lab resources immediately after testing so no Application Gateway v2, Public IP, or Private Endpoint charges continue to accrue:

```bash
terraform destroy
```

If you used the Azure CLI walkthrough instead of Terraform:

```bash
az group delete --name "ntlab-agwpl-cli-rg" --yes --no-wait
```

Confirm in the Azure Portal or with `az group list --output table` that the lab resource group is completely gone.
