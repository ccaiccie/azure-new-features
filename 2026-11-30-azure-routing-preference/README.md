# Azure Routing Preference for Public IP Addresses — Safe-by-Default Lab

Companion Terraform and Azure CLI lab for the **Network Technician** YouTube channel lecture on **Azure Routing Preference** (`Microsoft network` vs. `Internet` routing for Public IP addresses and Public IP prefixes).

- **Website:** https://www.techtohire.com
- **Free Daily Quiz:** https://quiz.techtohire.com
- **Courses:** https://learn.techtohire.com
- **Need help?** https://www.techtohire.com/about

## Safety & Cost Notice

- **Safe by default:** Every `enable_*` boolean in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` without editing variables creates **zero** Azure resources and incurs **$0**.
- **No VM required:** You can create and inspect Standard Public IPs and Public IP Prefixes directly without deploying virtual machines.
- **CLI dry-run:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly run `EXECUTE=1 ./cli-walkthrough.sh`.
- **Clean up:** Standard Public IPs and Public IP Prefixes are billable while allocated. Run `terraform destroy` or `az group delete` as soon as you finish verifying the IP tags.

## What This Lab Demonstrates

1. **`azurerm_public_ip.internet`** — Standard, zone-redundant (`["1", "2", "3"]`), static IPv4 Public IP with `ip_tags = { RoutingPreference = "Internet" }` (hot-potato / transit ISP routing).
2. **`azurerm_public_ip.microsoft`** — Standard, zone-redundant, static IPv4 Public IP using the default Microsoft global network (cold-potato routing).
3. **`azurerm_public_ip_prefix.lab_prefix`** (optional) — Standard, zone-redundant IPv4 `/31` Public IP Prefix. Note: `hashicorp/azurerm` currently exposes `ip_tags` on `azurerm_public_ip` but not on `azurerm_public_ip_prefix`; to create an Internet-routed prefix, use `az network public-ip prefix create --ip-tags RoutingPreference=Internet` (shown in `cli-walkthrough.sh`) or the Azure Portal.
4. **Immutability check** — Per the official Microsoft Learn documentation, you cannot change a Public IP's routing preference after creation; changing `ip_tags` in Terraform forces resource replacement.

## Quick Start (Terraform)

```bash
# 1. Validate locally without touching Azure
terraform fmt -check
terraform init -backend=false
terraform validate

# 2. Copy the example variables file and opt in to the resources you want
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars: set enable_resource_group = true and enable_public_ip_internet = true

# 3. Authenticate, plan, and apply
az login
terraform init
terraform plan
terraform apply

# 4. Tear down when finished
terraform destroy
```

## Quick Start (Azure CLI)

```bash
# Dry-run (prints commands only, creates nothing)
bash cli-walkthrough.sh

# Opt-in live execution
EXECUTE=1 bash cli-walkthrough.sh
```

## Official Sources

- [What is routing preference? — Microsoft Learn](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/routing-preference-overview)
- [Configure routing preference for a public IP address (Portal / CLI / PowerShell) — Microsoft Learn](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/routing-preference-cli)
- [Public IP addresses — Microsoft Learn](https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/public-ip-addresses)
- [Azure Bandwidth Pricing — Microsoft Azure](https://azure.microsoft.com/en-us/pricing/details/bandwidth/)
- [Terraform `azurerm_public_ip` documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip)
- [Terraform `azurerm_public_ip_prefix` documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip_prefix)
