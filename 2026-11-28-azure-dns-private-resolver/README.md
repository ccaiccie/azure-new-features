# Azure DNS Private Resolver — Opt-In Terraform & Azure CLI Lab

> **COST WARNING:** Azure DNS Private Resolver inbound and outbound endpoints bill until they are deleted. According to the official [Azure DNS pricing page](https://azure.microsoft.com/pricing/details/dns/) (US East), each **inbound endpoint** is **$180/month**, each **outbound endpoint** is **$180/month**, and each **DNS forwarding ruleset** is **$2.50/month**, all prorated to hours if discontinued earlier.
>
> **Safety default:** `create_resolver` defaults to `false`. Running `terraform apply` without opting in creates **zero** Azure resources. Destroy everything immediately after testing.

## What This Lab Creates (Only When `create_resolver = true`)

- One resource group (`rg-dns-resolver-lab`) in a single Azure region (`eastus` by default)
- One hub virtual network (`10.10.0.0/16`) with two dedicated `/28` subnets delegated exclusively to `Microsoft.Network/dnsResolvers`:
  - `snet-dns-inbound` (`10.10.0.0/28`)
  - `snet-dns-outbound` (`10.10.0.16/28`)
- One spoke virtual network (`10.20.0.0/16`) in the same region
- One sample Azure Private DNS zone (`azure.corp.example`) linked to the hub VNet
- One Azure DNS Private Resolver (`dnspr-hub-lab`) in the hub VNet
- One inbound endpoint (`in-hub-lab`, `Dynamic` by default -> assigns the 5th IP, `10.10.0.4`)
- One outbound endpoint (`out-hub-lab`)
- One DNS forwarding ruleset (`ruleset-hybrid-lab`) associated with the outbound endpoint
- One sample forwarding rule (`rule-onprem-corp`) for `onprem.corp.example.` targeting RFC 5737 documentation IPs (`192.0.2.53`, `198.51.100.53`, port `53`)
- One ruleset virtual network link (`link-spoke-to-ruleset`) attaching the ruleset to the spoke VNet

## Prerequisites

1. An Azure subscription with the `Microsoft.Network` resource provider registered:
   ```bash
   az provider register --namespace Microsoft.Network
   ```
2. [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.5.0`
3. [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) `>= 2.75.0` (the `dns-resolver` extension installs automatically on first `az dns-resolver` command)
4. Authenticate to Azure:
   ```bash
   az login
   az account set --subscription "<your-subscription-id>"
   ```

## Step 1: Safe Dry Run (Default: Zero Resources)

```bash
terraform init
terraform plan
```

With the default `create_resolver = false`, the plan shows **0 to add, 0 to change, 0 to destroy**.

## Step 2: Opt In and Deploy

Copy the example variables file and explicitly set `create_resolver = true`:

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars and change: create_resolver = true
terraform plan
terraform apply
```

Or pass the opt-in flag on the command line:

```bash
terraform apply -var="create_resolver=true"
```

## Step 3: Verify with Azure CLI (`az dns-resolver`)

Check the resolver, endpoints, ruleset, rules, and virtual network links using the official `az dns-resolver` extension commands:

```bash
# Inspect the Private Resolver
az dns-resolver show \
  --resource-group rg-dns-resolver-lab \
  --dns-resolver-name dnspr-hub-lab

# Inspect the Inbound Endpoint (check ipConfigurations for assigned private IP)
az dns-resolver inbound-endpoint show \
  --resource-group rg-dns-resolver-lab \
  --dns-resolver-name dnspr-hub-lab \
  --name in-hub-lab

# Inspect the Outbound Endpoint
az dns-resolver outbound-endpoint show \
  --resource-group rg-dns-resolver-lab \
  --dns-resolver-name dnspr-hub-lab \
  --name out-hub-lab

# Inspect the DNS Forwarding Ruleset
az dns-resolver forwarding-ruleset show \
  --resource-group rg-dns-resolver-lab \
  --name ruleset-hybrid-lab

# List Forwarding Rules in the Ruleset
az dns-resolver forwarding-rule list \
  --resource-group rg-dns-resolver-lab \
  --ruleset-name ruleset-hybrid-lab

# List Virtual Network Links on the Ruleset
az dns-resolver vnet-link list \
  --resource-group rg-dns-resolver-lab \
  --ruleset-name ruleset-hybrid-lab
```

To test actual end-to-end DNS resolution, deploy a test VM in the spoke VNet (with default Azure-provided DNS — no VM DNS client changes required) and query a record in `onprem.corp.example` over ExpressRoute or VPN to your real on-premises DNS servers, or query `azure.corp.example` from on-premises via a conditional forwarder pointing to the inbound endpoint IP (`10.10.0.4`).

## Step 4: Destroy Everything (Stop Billing Immediately)

Run `terraform destroy` as soon as you finish verifying:

```bash
terraform destroy -var="create_resolver=true"
```

If you ever delete resources manually with the Azure CLI instead of Terraform, remember the official Azure dependency restriction: **you cannot delete an outbound endpoint until you first delete its DNS forwarding ruleset and the virtual network links under that ruleset**.

Verify nothing remains in the resource group:

```bash
az group show --name rg-dns-resolver-lab
```

## Official Documentation Sources

- [What is Azure DNS Private Resolver?](https://learn.microsoft.com/en-us/azure/dns/dns-private-resolver-overview)
- [Azure DNS Private Resolver endpoints and rulesets](https://learn.microsoft.com/en-us/azure/dns/private-resolver-endpoints-rulesets)
- [Quickstart: Create an Azure DNS Private Resolver using the Azure portal](https://learn.microsoft.com/en-us/azure/dns/dns-private-resolver-get-started-portal)
- [Azure CLI `az dns-resolver` reference](https://learn.microsoft.com/en-us/cli/azure/dns-resolver?view=azure-cli-latest)
- [Azure DNS pricing](https://azure.microsoft.com/pricing/details/dns/)
- [Terraform `azurerm` Private DNS Resolver resources](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_resolver)
