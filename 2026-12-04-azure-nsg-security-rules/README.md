# Azure Network Security Groups: Rule Priority, Default Rules, Service Tags, and Safe Lab

Target repo path: `ccaiccie/azure-new-features/2026-12-04-azure-nsg-security-rules`

This lab accompanies the Azure Network Security Groups (NSG) lesson and provides:
1. A **safe-by-default Terraform configuration** using official `hashicorp/azurerm` resources where every `enable_*` flag defaults to `false`, so `terraform apply` creates zero resources unless you explicitly opt in.
2. A **dry-run Azure CLI walkthrough** (`cli-walkthrough.sh`) where `EXECUTE=0` is the default.
3. A **local, offline Python rule-priority simulator** (`rule_simulator.py` + `sample_rules.txt`) clearly labeled as an educational model with no network calls.

## Cost and Safety Notice

- Network security groups themselves have no separate charge on the official Azure Virtual Network pricing page, and Virtual Networks are free of charge; however, **resources protected by NSGs** (such as virtual machines, NAT Gateways, Load Balancers, peering traffic, and flow log storage) are billed. Always check current pricing on the official Azure Virtual Network pricing page before opting in.
- Every `enable_*` flag in `variables.tf` defaults to `false`:
  - `enable_resource_group = false`
  - `enable_network = false`
  - `enable_nsg = false`
  - `enable_nsg_rules = false`
  - `enable_subnet_association = false`
- All IP prefixes in this lab use RFC 5737 documentation ranges (`192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`).
- `variables.tf` includes validation blocks that reject wildcard sources (`0.0.0.0/0`, `*`, `Internet`, `Any`, `::/0`) for administrative ports (`22` and `3389`). In production, prefer Azure Bastion instead of opening SSH or RDP to the internet.
- Never commit `terraform.tfvars`, `.terraform/`, `*.tfstate`, keys, or real subscription IDs.

## Quick Offline Validation (Zero Cloud Resources)

### 1. Run the offline rule-priority simulator
```bash
python3 rule_simulator.py
```

### 2. Inspect the dry-run Azure CLI commands
```bash
bash cli-walkthrough.sh
```
Because `EXECUTE=0` by default, this prints the exact `az network nsg create`, `az network nsg rule create`, and `az network vnet subnet update` commands without calling Azure.

### 3. Validate Terraform offline
```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Opting In (Optional, Your Own Subscription)

1. Copy `terraform.tfvars.example` to `terraform.tfvars` (ignored by `.gitignore`).
2. Set `subscription_id` to your own authorized Azure subscription ID and flip the specific `enable_*` flags you want to `true`.
3. Run `terraform plan` to review every resource before running `terraform apply`.
4. Run `terraform destroy` when finished so no resources remain.

## Official Sources

All official documentation links below were verified to return first-hop HTTP 200:

- Azure network security groups overview: https://learn.microsoft.com/en-us/azure/virtual-network/network-security-groups-overview
- How network security groups filter network traffic: https://learn.microsoft.com/en-us/azure/virtual-network/network-security-group-how-it-works
- Create, change, or delete a network security group: https://learn.microsoft.com/en-us/azure/virtual-network/manage-network-security-group
- Azure service tags overview: https://learn.microsoft.com/en-us/azure/virtual-network/service-tags-overview
- Application security groups: https://learn.microsoft.com/en-us/azure/virtual-network/application-security-groups
- Tutorial: Filter network traffic with an NSG: https://learn.microsoft.com/en-us/azure/virtual-network/tutorial-filter-network-traffic
- Diagnose a virtual machine network traffic filter problem: https://learn.microsoft.com/en-us/azure/virtual-network/diagnose-network-traffic-filter-problem
- Default outbound access in Azure: https://learn.microsoft.com/en-us/azure/virtual-network/ip-services/default-outbound-access
- Azure Virtual Network FAQ: https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-faq
- Create, change, or delete a network interface: https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-network-interface
- Network Watcher IP flow verify overview: https://learn.microsoft.com/en-us/azure/network-watcher/ip-flow-verify-overview
- Virtual network flow logs overview: https://learn.microsoft.com/en-us/azure/network-watcher/vnet-flow-logs-overview
- Azure subscription and service limits, quotas, and constraints: https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits
- Azure CLI `az network nsg`: https://learn.microsoft.com/en-us/cli/azure/network/nsg?view=azure-cli-latest
- Azure CLI `az network nsg rule`: https://learn.microsoft.com/en-us/cli/azure/network/nsg/rule?view=azure-cli-latest
- Azure CLI `az network vnet subnet`: https://learn.microsoft.com/en-us/cli/azure/network/vnet/subnet?view=azure-cli-latest
- Virtual Network pricing: https://azure.microsoft.com/en-us/pricing/details/virtual-network/
- Terraform `azurerm_network_security_group`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_group
- Terraform `azurerm_network_security_rule`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_security_rule
- Terraform `azurerm_subnet_network_security_group_association`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_network_security_group_association
- Terraform `azurerm_virtual_network`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network
- Terraform `azurerm_subnet`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet
- Terraform `azurerm_resource_group`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group
- Terraform `azurerm_network_service_tags` data source: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/data-sources/network_service_tags
