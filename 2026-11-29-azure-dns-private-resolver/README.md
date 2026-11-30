# Azure DNS Private Resolver — Safe-by-Default Terraform & Azure CLI Lab

Companion lab for the Network Technician class on **Azure DNS Private Resolver** (`ccaiccie/azure-new-features/2026-11-29-azure-dns-private-resolver`).

## Cost Warning (Read Before Enabling Flags)

By default, **all deployment flags are `false`** (`enable_network = false`, `enable_dns_resolver = false`, `enable_private_dns_zone = false`). Running `terraform plan` or `terraform apply` with default values creates **zero resources** and incurs **$0**.

If you opt in and deploy real resources, Azure DNS Private Resolver endpoints bill continuously from creation until deletion (prorated hourly). Official US East retail pricing (verify current rates on the [Azure DNS Pricing page](https://azure.microsoft.com/en-us/pricing/details/dns/)):

| Component | Official US Retail Rate |
|---|---|
| Inbound endpoint | $180/month per endpoint (prorated hourly) |
| Outbound endpoint | $180/month per endpoint (prorated hourly) |
| DNS forwarding ruleset | $2.50/month per ruleset (prorated hourly) |
| Private DNS zone (optional) | $0.50/month per zone (first 25 zones) + $0.40 per million queries |

You do **not** need to provision real paid resources to follow the walkthrough.

## What This Lab Demonstrates

When enabled, the Terraform configuration creates:

1. **Hub Virtual Network** (`10.10.0.0/16`) with two dedicated `/28` subnets delegated to `Microsoft.Network/dnsResolvers`:
   - `snet-dns-inbound` (`10.10.1.0/28`) with an attached NSG allowing UDP/TCP port 53 only from `allowed_dns_source_cidrs`.
   - `snet-dns-outbound` (`10.10.2.0/28`).
2. **Azure DNS Private Resolver** (`azurerm_private_dns_resolver`) in the hub VNet.
3. **One Inbound Endpoint** (`azurerm_private_dns_resolver_inbound_endpoint`) using dynamic IP allocation (normally assigned the 5th IP in the subnet, e.g., `10.10.1.4`).
4. **One Outbound Endpoint** (`azurerm_private_dns_resolver_outbound_endpoint`).
5. **One DNS Forwarding Ruleset** (`azurerm_private_dns_resolver_dns_forwarding_ruleset`), **one Forwarding Rule** (`azurerm_private_dns_resolver_forwarding_rule`) for `corp.contoso.local.` pointing to on-premises DNS (`10.100.0.2:53`), and **one VNet Link** (`azurerm_private_dns_resolver_virtual_network_link`) to the hub VNet.
6. **Optional Private DNS Zone** (`azure.contoso.internal`) linked to the hub VNet with a sample `app` A record (`10.10.10.20`).

> **Loop Prevention Note:** The ruleset linked to the hub VNet only forwards on-premises domains (`corp.contoso.local.`). It never forwards back to the hub's own inbound endpoint IP, preventing DNS resolution loops.

## Safe-by-Default Terraform Walkthrough

```bash
cd lab
cp terraform.tfvars.example terraform.tfvars

# Initialize and verify zero resources are created by default
terraform init
terraform plan
```

Expected output with default flags:

```text
No changes. Your infrastructure matches the configuration.
```

### Optional Paid Opt-In (Only If You Intentionally Want to Provision)

Edit `terraform.tfvars` and set:

```hcl
enable_network          = true
enable_dns_resolver     = true
enable_private_dns_zone = true
```

Then run:

```bash
az login
terraform plan
terraform apply
```

Check the assigned inbound endpoint IP:

```bash
terraform output inbound_endpoint_ip
```

## Matching Azure CLI Walkthrough

The file [`azure-cli-walkthrough.sh`](azure-cli-walkthrough.sh) contains the exact matching `az dns-resolver` commands. It defaults to `RUN_APPLY=false` (dry-run only):

```bash
bash azure-cli-walkthrough.sh
```

To execute it against a real subscription (creates billable endpoints):

```bash
RUN_APPLY=true bash azure-cli-walkthrough.sh
```

## Destroy and Cleanup Guidance

### Terraform Cleanup

Always destroy the lab immediately after testing so endpoints stop billing:

```bash
terraform destroy
```

Confirm in Azure that no endpoints remain:

```bash
az dns-resolver list --resource-group rg-dns-resolver-lab -o table
```

### Azure CLI Cleanup (Required Deletion Order)

Per Microsoft Learn restrictions, **you cannot delete an outbound endpoint until its DNS forwarding ruleset and virtual network links are deleted first**:

```bash
az dns-resolver vnet-link delete -g rg-dns-resolver-lab --ruleset-name ruleset-onprem-lab -n link-hub-to-onprem-ruleset --yes
az dns-resolver forwarding-ruleset delete -g rg-dns-resolver-lab -n ruleset-onprem-lab --yes
az dns-resolver outbound-endpoint delete -g rg-dns-resolver-lab --dns-resolver-name dnspr-hub-lab -n out-hub-lab --yes
az dns-resolver inbound-endpoint delete -g rg-dns-resolver-lab --dns-resolver-name dnspr-hub-lab -n in-hub-lab --yes
az dns-resolver delete -g rg-dns-resolver-lab -n dnspr-hub-lab --yes
az group delete -n rg-dns-resolver-lab --yes --no-wait
```

## Official Documentation References

- [What is Azure DNS Private Resolver?](https://learn.microsoft.com/en-us/azure/dns/dns-private-resolver-overview)
- [Azure DNS Private Resolver endpoints and rulesets](https://learn.microsoft.com/en-us/azure/dns/private-resolver-endpoints-rulesets)
- [Quickstart: Create an Azure DNS Private Resolver using the Azure portal](https://learn.microsoft.com/en-us/azure/dns/dns-private-resolver-get-started-portal)
- [What is IP address 168.63.129.16?](https://learn.microsoft.com/en-us/azure/virtual-network/what-is-ip-address-168-63-129-16)
- [Azure DNS Pricing](https://azure.microsoft.com/en-us/pricing/details/dns/)
- [Terraform azurerm_private_dns_resolver documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_resolver)
