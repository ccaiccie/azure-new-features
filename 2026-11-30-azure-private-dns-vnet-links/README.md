# Azure Private DNS Virtual Network Links & Auto-Registration Lab

Safe-by-default Terraform and Azure CLI lab demonstrating how Azure Private DNS virtual network links connect VNets for private name resolution and automatic VM DNS record registration.

## Safety & Cost Notice

- **Zero resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` out of the box creates **0 billable resources**.
- **No VMs, public IPs, or VPNs:** This lab uses RFC 1918 documentation address space (`10.40.0.0/16` and `10.41.0.0/16`) and never creates VMs or public IP addresses.
- **CLI dry-run by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly run `EXECUTE=1 bash cli-walkthrough.sh`.
- **Pricing pointer:** Per the official Azure DNS pricing page, virtual network links have no separate listed link charge, while Private DNS zones and DNS queries are billed according to current regional Azure DNS rates. Always review the official pricing page and run `terraform destroy` when finished.

## Architecture

- **Private DNS Zone:** `corp.internal.example` (`azurerm_private_dns_zone`)
- **Registration VNet (`10.40.0.0/16`):** Linked with `registration_enabled = true` (`azurerm_private_dns_zone_virtual_network_link`) so VMs deployed in this VNet can auto-register their primary NIC A records.
- **Resolution VNet (`10.41.0.0/16`):** Linked with `registration_enabled = false` so workloads in this VNet can resolve records in `corp.internal.example` without registering VM records there.
- **Optional Sample Record:** `app01.corp.internal.example -> 10.40.1.10` (`azurerm_private_dns_a_record`).

## Quick Start (Safe Validation — Zero Azure Changes)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Optional Opt-In Deployment

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set the `enable_*` flags you want to `true`.
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Verify links in Azure CLI:
   ```bash
   az network private-dns link vnet list \
     --resource-group rg-pdns-vnet-links-lab \
     --zone-name corp.internal.example \
     --output table
   ```
5. Tear down immediately when done:
   ```bash
   terraform destroy
   ```

## Official Documentation Sources

- [What is a virtual network link in Azure Private DNS?](https://learn.microsoft.com/en-us/azure/dns/private-dns-virtual-network-links)
- [What is the autoregistration feature of Azure Private DNS?](https://learn.microsoft.com/en-us/azure/dns/private-dns-autoregistration)
- [What is Azure Private DNS?](https://learn.microsoft.com/en-us/azure/dns/private-dns-overview)
- [Azure DNS Pricing](https://azure.microsoft.com/pricing/details/dns/)
- [Terraform `azurerm_private_dns_zone`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_zone)
- [Terraform `azurerm_private_dns_zone_virtual_network_link`](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_dns_zone_virtual_network_link)
