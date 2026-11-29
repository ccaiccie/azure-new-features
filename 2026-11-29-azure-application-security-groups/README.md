# Azure Application Security Groups (ASGs) Practice Lab

Safe-by-default Terraform and Azure CLI lab demonstrating how to group virtual machine network interfaces (NICs) by application role using **Azure Application Security Groups** and reference those groups inside **Network Security Group (NSG)** rules.

## Safety & Cost Defaults

- **`enable_application_security_groups = false`** (default)
- **`enable_nsg_rules = false`** (default)
- **`enable_sample_nics = false`** (default)

With the default flags, `terraform apply` creates only the resource group, virtual network (`10.40.0.0/16`), two subnets (`snet-app-tier` and `snet-data-tier`), and an empty NSG associated to those subnets — zero ASGs, zero extra NSG rules, and zero billable VMs or Public IPs.

> **Cost Notice:** Azure Virtual Network and Application Security Groups have no separate pricing line item on the official Azure Virtual Network pricing page (`https://azure.microsoft.com/en-us/pricing/details/virtual-network/`). However, if you attach billable resources such as Virtual Machines, OS disks, Public IPs, or VNet Peering to this lab, those resources bill until deleted. Always destroy the lab when done.

## Architecture (When Opted In)

Following the official Microsoft Learn ASG design pattern:

| ASG Name | Role | Sample NIC / Subnet |
|---|---|---|
| `AsgWeb` | Web tier | `nic-web-01` in `snet-app-tier` (`10.40.1.0/24`) |
| `AsgLogic` | Business logic tier | `nic-logic-01` in `snet-app-tier` (`10.40.1.0/24`) |
| `AsgDb` | Database tier | `nic-db-01` in `snet-data-tier` (`10.40.2.0/24`) |

All NICs reside in the same Virtual Network (`vnet-asg-lab`), satisfying the official Microsoft Learn same-VNet constraint for ASG membership and ASG-to-ASG NSG rules.

### Opt-In NSG Rules (`nsg-asg-lab`)

| Priority | Name | Source | Destination | Port / Protocol | Action |
|---|---|---|---|---|---|
| 100 | `Allow-HTTP-Inbound-Internet` | `Internet` | `AsgWeb` | `80 / TCP` | Allow |
| 110 | `Allow-Database-BusinessLogic` | `AsgLogic` | `AsgDb` | `1433 / TCP` | Allow |
| 120 | `Deny-Database-All` | `*` | `AsgDb` | `1433 / Any` | Deny |

## Quick Start (Terraform)

```bash
cd lab
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
```

To opt in to creating the ASGs, sample NIC associations, and NSG rules:

```bash
terraform apply \
  -var="enable_application_security_groups=true" \
  -var="enable_nsg_rules=true" \
  -var="enable_sample_nics=true"
```

## Azure CLI Walkthrough

`cli-walkthrough.sh` defaults to dry-run mode (prints commands without creating resources). To execute:

```bash
chmod +x cli-walkthrough.sh
./cli-walkthrough.sh            # Dry-run: print commands only
RUN_APPLY=1 ./cli-walkthrough.sh # Create resources
```

To verify effective security rules on a NIC attached to a running VM:

```bash
az network nic list-effective-nsg \
  --resource-group rg-asg-cli-lab \
  --name nic-db-01 \
  --output table
```

## Teardown & Cleanup

### Terraform

```bash
terraform destroy
```

### Azure CLI

```bash
az group delete --name rg-asg-cli-lab --yes --no-wait
```

Confirm in the Azure Portal or with `az group exists --name rg-asg-lab-01` that no lab resources remain.

## Official Sources

- [Application security groups overview (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/virtual-network/application-security-groups)
- [Azure networking limits (Microsoft Learn)](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits)
- [Azure Virtual Network pricing](https://azure.microsoft.com/en-us/pricing/details/virtual-network/)
- [Azure CLI `az network asg` reference](https://learn.microsoft.com/en-us/cli/azure/network/asg)
- [Terraform `azurerm_application_security_group`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_security_group)
- [Terraform `azurerm_network_interface_application_security_group_association`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface_application_security_group_association)
- [Terraform `azurerm_network_security_rule`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule)
