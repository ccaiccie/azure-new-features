# Azure Virtual Network Service Endpoint Policies Lab (Terraform + Azure CLI)

This lab demonstrates how to restrict outbound Azure Storage traffic over a `Microsoft.Storage` Virtual Network service endpoint to specific allow-listed Azure Storage accounts while denying all other storage accounts.

## Safe-by-Default Cost Protection

- **Service endpoints and service endpoint policies:** According to Microsoft Learn, there is **no extra charge** for using Virtual Network service endpoints or service endpoint policies. Standard pricing for underlying Azure services (such as Azure Storage or test VMs) applies as usual.
- **Default Terraform flags:** `enable_storage_account = false` and `enable_service_endpoint_policy = false`.
- A default `terraform apply` creates only the resource group, VNet, subnet (with `Microsoft.Storage` enabled), and NSG — **zero billable storage accounts** and **zero test VMs**.
- Enable `enable_storage_account = true` and `enable_service_endpoint_policy = true` only when you are ready to run live allowed-vs-denied data-plane tests, and destroy everything immediately afterward.

## Prerequisites

- An active Azure subscription (`az login`).
- Terraform `>= 1.5.0` and Azure CLI `>= 2.0.28`.
- **Important warning:** Do not associate a service endpoint policy with a subnet that hosts managed Azure services (other than Azure SQL Managed Instance), and ensure all application storage dependencies are listed before associating the policy.

## Quick Start (Terraform)

```bash
cd lab
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
terraform apply
```

### Enabling Live Allowed vs. Denied Testing

1. Edit `terraform.tfvars` with globally unique storage account names and set:
   ```hcl
   enable_storage_account         = true
   enable_service_endpoint_policy = true
   ```
2. Run `terraform apply`.
3. From a test VM placed in `snet-app` (or via Azure Storage operations from that subnet), verify:
   - Access to `allowed_storage_account_name` succeeds over the `Microsoft.Storage` service endpoint.
   - Access to `denied_storage_account_name` (and any other unlisted storage account in any region) is denied, even though `snet-app` is allowed in that storage account's VNet firewall rule.

## Quick Start (Azure CLI)

See [cli-lab.sh](cli-lab.sh) for the official Microsoft Learn Azure CLI sequence:
1. Create resource group, VNet, and subnet with `--service-endpoints Microsoft.Storage`.
2. Attach an outbound NSG allowing `Storage` and denying `Internet`.
3. Create two StorageV2 accounts with `--default-action Deny` and VNet rules for the subnet.
4. Create the service endpoint policy (`az network service-endpoint policy create`) and definition (`az network service-endpoint policy-definition create`) referencing only the allowed account's resource ID.
5. Associate the policy on the subnet (`az network vnet subnet update --service-endpoint-policy ...`).

## Cleanup / Destroy

Always tear down lab resources when finished to avoid ongoing storage or compute charges:

**Terraform:**
```bash
terraform destroy
```

**Azure CLI:**
```bash
az group delete --name test-rg --yes --no-wait
```

## Official References

- [Virtual network service endpoint policies for Azure Storage (Overview)](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-service-endpoint-policies-overview)
- [Create and associate service endpoint policies](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-service-endpoint-policies)
- [Azure Virtual Network service endpoints](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-network-service-endpoints-overview)
- [Terraform azurerm_subnet_service_endpoint_storage_policy](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_service_endpoint_storage_policy)
