# Azure Application Gateway Private Deployment — Safe Lab

Safe-by-default Terraform configuration and Azure CLI walkthrough for **Azure Application Gateway v2 Private Deployment** (`Standard_v2` / `WAF_v2`).

> **Cost & Safety Notice:** All `enable_*` flags in Terraform default to `false`, and `cli-walkthrough.sh` runs in dry-run mode (`EXECUTE=0`) by default. Running `terraform apply` or `./cli-walkthrough.sh` as-is creates **zero** Azure resources and incurs **zero** charges. Azure Application Gateway v2 is a billable resource once enabled — always tear down your resource group when finished testing.

## What This Lab Covers

- Private-only frontend IP configuration on Application Gateway v2 with **no Public IP address resource**
- Mandatory **Subnet Delegation** to `Microsoft.Network/applicationGateways` (required as of May 5, 2025 for new and existing Private Application Gateway deployments)
- Restrictive **Network Security Group (NSG)** without an inbound `GatewayManager` rule, allowing `AzureLoadBalancer` for health probes, and enforcing a `DenyAll` outbound rule
- Optional **Route Table (UDR)** overriding `0.0.0.0/0` to a `VirtualAppliance` next hop
- Feature registration (`Microsoft.Network/EnableApplicationGatewayNetworkIsolation`) and the alternative **Network Isolated** deployment tier in the Azure portal

## Important Official Limitations

- **No Private Link on private-only frontends:** Application Gateway does not support Private Link configuration for tunneling traffic through private endpoints when using a private-only frontend IP configuration.
- **No direct Internet egress on private-only frontends:** A private-only frontend (no public IP frontend associated with a request routing rule) cannot egress traffic to the Internet. Use **Virtual Network NAT** or forward traffic to a **virtual appliance** with Internet access if you must reach Internet-facing backends.
- **AGIC v1.7 minimum:** You must use AGIC v1.7 to configure a private-only frontend IP configuration.
- **Global VNet peering + Private Endpoint drop:** Backend targets or Key Vault references using a private endpoint in a VNet reachable via global VNet peering have traffic dropped (unhealthy status).
- **Network Watcher:** Connection troubleshoot and NSG diagnostics return an error.
- **Mixed subnet coexistence:** If a subnet shares Application Gateway v2 deployments created both before and after enabling the private deployment feature, NSG and route table functionality work only with the earlier gateway until you reprovision the earlier gateway or deploy in a different subnet.

## Quick Start (Zero-Cost Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To inspect the Azure CLI commands without creating resources:

```bash
bash ./cli-walkthrough.sh
```

## Opting In to Deploy (Billable)

1. Ensure your subscription either has `Microsoft.Network/EnableApplicationGatewayNetworkIsolation` in `Registered` state (registration can take up to 30 minutes) or create via the **Network Isolated** deployment tier in the Azure portal.
2. Copy `terraform.tfvars.example` to `terraform.tfvars` and set the desired `enable_*` flags to `true`.
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Tear down with `terraform destroy` when done.

## Files

- `versions.tf` — Terraform and AzureRM provider version constraints
- `variables.tf` — All `enable_*` opt-in flags (default `false`) and network parameters
- `main.tf` — Conditional resource group, VNet, delegated subnet, restrictive NSG, optional `0.0.0.0/0` route table, and private-only Application Gateway v2
- `outputs.tf` — Safety status and conditional resource outputs
- `terraform.tfvars.example` — Safe default variable template
- `cli-walkthrough.sh` — Dry-run (`EXECUTE=0`) Azure CLI walkthrough
- `.gitignore` — Excludes state files, `*.tfvars`, keys, and VM images

## Official Microsoft Sources

- [Private Application Gateway deployment](https://learn.microsoft.com/en-us/azure/application-gateway/application-gateway-private-deployment)
- [Application Gateway deployment tiers](https://learn.microsoft.com/en-us/azure/application-gateway/deployment-tier)
- [Understanding DNS resolution in Application Gateway](https://learn.microsoft.com/en-us/azure/application-gateway/application-gateway-dns-resolution)
- [What is Azure Application Gateway?](https://learn.microsoft.com/en-us/azure/application-gateway/overview)
- [How an application gateway works](https://learn.microsoft.com/en-us/azure/application-gateway/how-application-gateway-works)
- [Application Gateway components](https://learn.microsoft.com/en-us/azure/application-gateway/application-gateway-components)
- [Application Gateway configuration overview](https://learn.microsoft.com/en-us/azure/application-gateway/configuration-overview)
- [Application Gateway frontend IP address configuration](https://learn.microsoft.com/en-us/azure/application-gateway/configuration-frontend-ip)
- [Application Gateway infrastructure configuration](https://learn.microsoft.com/en-us/azure/application-gateway/configuration-infrastructure)
- [Application Gateway frequently asked questions](https://learn.microsoft.com/en-us/azure/application-gateway/application-gateway-faq)
- [Understanding Application Gateway pricing](https://learn.microsoft.com/en-us/azure/application-gateway/understanding-pricing)
- [Application Gateway pricing](https://azure.microsoft.com/en-us/pricing/details/application-gateway/)
- [Azure CLI: az network application-gateway](https://learn.microsoft.com/en-us/cli/azure/network/application-gateway?view=azure-cli-latest)
- [Add or remove a subnet delegation](https://learn.microsoft.com/en-us/azure/virtual-network/manage-subnet-delegation)
- [What is Azure NAT Gateway?](https://learn.microsoft.com/en-us/azure/nat-gateway/nat-overview)
- [Azure Application Gateway Private Link](https://learn.microsoft.com/en-us/azure/application-gateway/private-link)
- [Configure Azure Application Gateway Private Link](https://learn.microsoft.com/en-us/azure/application-gateway/private-link-configure)
