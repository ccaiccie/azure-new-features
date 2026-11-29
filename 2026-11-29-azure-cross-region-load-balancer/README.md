# Azure Cross-region Load Balancer (Global Tier) — Terraform & Azure CLI Lab

A safe-by-default practice lab demonstrating **Azure Cross-region Load Balancer** (Azure Standard Load Balancer, Global tier):
- Static anycast Global-tier Public IP in an official **Home region** (`eastus2` by default)
- Global-tier Standard Load Balancer (`sku = "Standard"`, `sku_tier = "Global"`)
- Two regional Standard Load Balancers (`eastus` and `westus2` by default) attached to the Global backend pool via `backend_address_ip_configuration_id`
- Official port-matching rule: the Global load-balancing rule `backend_port` matches the `frontend_port` of the regional Standard Load Balancer rules

## Cost & Safety Warning

> **Safe by default:** Both `enable_regional_load_balancer` and `enable_global_load_balancer` default to `false`. Running `terraform init`, `terraform plan`, or `terraform apply` with default variables creates **zero billable resources**.
>
> When you enable these flags, Azure bills for Standard Load Balancer rules (hourly), Static Public IPv4 addresses (Regional and Global tiers, hourly), data processed on regional load balancers, and outbound bandwidth **until you delete the resources**.

## Prerequisites

- Terraform `>= 1.6.0`
- Azure CLI (`az login` completed with an active subscription)

## Quick Start (Safe Dry Run)

```bash
cd lab
terraform init
terraform validate
terraform plan
```

With default variables, `terraform plan` reports `0 to add, 0 to change, 0 to destroy`.

## Deploying the Lab (Billable)

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Edit `terraform.tfvars` and set:
   ```hcl
   enable_regional_load_balancer = true
   enable_global_load_balancer   = true
   ```
3. Review and apply:
   ```bash
   terraform plan
   terraform apply
   ```
4. Inspect the outputs (`global_public_ip`, `regional_r1_public_ip`, `regional_r2_public_ip`).
5. *(Optional)* Attach backend VMs with an HTTP listener on port 80 and NSG rules allowing TCP 80 into each regional backend pool, then test geo-proximity routing and regional failover by stopping one region's backend service and observing the ~5-second global health probe remove that region from rotation.

## Azure CLI Equivalent

Run `cli-lab.sh` in dry-run mode first to inspect every `az network cross-region-lb` and `az network lb` command:

```bash
chmod +x cli-lab.sh
./cli-lab.sh
```

To execute against your active Azure CLI subscription:

```bash
DRY_RUN=false ./cli-lab.sh
```

## Destroy / Cleanup Guidance

Always tear down the lab as soon as you finish testing so hourly Load Balancer and Static Public IP charges stop:

### Terraform cleanup
```bash
terraform destroy
```
Verify no resources remain in the lab resource groups:
```bash
az group list --query "[?starts_with(name, 'nt-crlb-lab')].name" -o table
```

### Azure CLI cleanup
```bash
az group delete --name nt-crlb-cli-global-rg --yes --no-wait
az group delete --name nt-crlb-cli-r1-rg --yes --no-wait
az group delete --name nt-crlb-cli-r2-rg --yes --no-wait
```

## Official Documentation References

- [Global load balancer overview](https://learn.microsoft.com/en-us/azure/load-balancer/cross-region-overview)
- [Tutorial: Deploy a global load balancer with ARM templates](https://learn.microsoft.com/en-us/azure/load-balancer/tutorial-deploy-cross-region-load-balancer-template)
- [Azure Load Balancer SKUs](https://learn.microsoft.com/en-us/azure/load-balancer/skus)
- [Azure Load Balancer pricing](https://azure.microsoft.com/en-us/pricing/details/load-balancer/)
- [Azure IP Addresses pricing](https://azure.microsoft.com/en-us/pricing/details/ip-addresses/)
- [Terraform azurerm_lb documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/lb)
