# Azure Private Endpoint Network Policies — Safe Terraform & Azure CLI Lab

Companion lab for the Network Technician video **Azure Private Endpoint Network Policies: NSG, UDR, and Safe Lab**.

## What This Lab Covers

- How the subnet-level `private_endpoint_network_policies` setting controls whether **Network Security Groups (NSGs)** and **User-Defined Routes (UDRs / Route Tables)** apply to Azure Private Endpoints in that subnet.
- The four official policy modes:
  - `Disabled` (default)
  - `Enabled` (both NSG and Route Table policies)
  - `NetworkSecurityGroupEnabled` (NSG policies only)
  - `RouteTableEnabled` (Route Table / UDR policies only)
- Safe, opt-in Terraform configuration (`azurerm_subnet`) and dry-run-by-default Azure CLI commands (`cli-walkthrough.sh`).

## Safety & Cost Warning

- **Zero billable resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **0 resources**.
- **No separate charge for the policy flag:** Per the official Azure documentation, toggling `privateEndpointNetworkPolicies` on a subnet has no separate listed charge.
- **Billable opt-in resources:** If you set `enable_private_endpoint = true`, Azure provisions a Private Endpoint (hourly + inbound/outbound data processing charges per the official Azure Private Link pricing page) and a Storage Account. Always run `terraform destroy` when finished.
- **Dry-run CLI:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands unless you explicitly run `EXECUTE=1`.

## Quick Validation (Offline, Zero Cost)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Optional Live Walkthrough

1. Copy `terraform.tfvars.example` to `terraform.tfvars` (ignored by `.gitignore`).
2. To test subnet policy toggles without deploying a billable private endpoint, set:
   - `enable_network_foundation = true`
   - `enable_nsg = true`
   - `enable_route_table = true`
   - `private_endpoint_network_policies = "Enabled"` (or `"NetworkSecurityGroupEnabled"` / `"RouteTableEnabled"`)
3. Run `terraform plan` and inspect every resource before `terraform apply`.
4. To preview the Azure CLI commands safely:

```bash
bash ./cli-walkthrough.sh
```

5. Clean up immediately when finished:

```bash
terraform destroy
```

## Official Sources

- Manage network policies for private endpoints: https://learn.microsoft.com/en-us/azure/private-link/disable-private-endpoint-network-policy
- What is a private endpoint? (overview, routing, limitations): https://learn.microsoft.com/en-us/azure/private-link/private-endpoint-overview
- Terraform `azurerm_subnet` resource docs: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet
- Azure Private Link pricing: https://azure.microsoft.com/en-us/pricing/details/private-link/
- Azure subscription and service limits (Private Link): https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits
