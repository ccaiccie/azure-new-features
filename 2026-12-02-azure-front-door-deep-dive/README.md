# Azure Front Door Deep Dive — Safe-by-Default Terraform Lab

This lab accompanies the **Azure Front Door Deep Dive: Anycast Routing, WAF, and Origin Groups** class for network technicians.

## Cost & Safety Guardrail (Read First)

Azure Front Door profiles incur an **hourly base fee** for as long as they remain deployed — even with zero incoming traffic (official Azure pricing lists $35/month for Standard and $330/month for Premium, plus request and outbound data transfer charges; always verify current pricing at [Azure Front Door Pricing](https://azure.microsoft.com/en-us/pricing/details/frontdoor/)).

To prevent accidental charges, this Terraform configuration is **safe by default**:

- `enable_front_door_profile = false` (default)
- `enable_front_door_endpoint = false` (default)
- `enable_waf_policy = false` (default)

Running `terraform plan` or `terraform apply` with defaults creates **zero billable resources**.

## What This Skeleton Demonstrates

Using exact HashiCorp `azurerm` provider resource names:

- **Control Plane**:
  - `azurerm_cdn_frontdoor_profile` (`Standard_AzureFrontDoor` or `Premium_AzureFrontDoor`, `response_timeout_seconds = 60`)
  - `azurerm_cdn_frontdoor_endpoint`
  - `azurerm_cdn_frontdoor_route` (HTTPS redirect enabled, caching omitted/disabled by default)
  - Optional `azurerm_cdn_frontdoor_firewall_policy` (starts in `Detection` mode) and `azurerm_cdn_frontdoor_security_policy`
- **Data Plane**:
  - `azurerm_cdn_frontdoor_origin_group` (`HEAD` HTTPS health probe on `/healthz`, `interval_in_seconds = 30`, `sample_size = 4`, `successful_samples_required = 3`, `additional_latency_in_milliseconds = 0`)
  - Two `azurerm_cdn_frontdoor_origin` skeletons (`origin-a-eastus` and `origin-b-westeurope`) with `certificate_name_check_enabled = true`

## Step 1: Safe Zero-Cost Walkthrough (No Paid Resources Required)

You can inspect the full configuration and run a zero-resource plan without creating anything billable:

```bash
cd lab
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

Expected result with defaults: `No changes. Your infrastructure matches the configuration.` (0 to add, 0 to change, 0 to destroy).

## Step 2: Optional Temporary Deployment (Billable — Tear Down Same Day)

Only if you intentionally want to test in an Azure sandbox subscription:

1. Authenticate with Azure CLI (`az login` and `az account set --subscription "<your-sandbox-id>"`).
2. Edit your local `terraform.tfvars` (excluded by `.gitignore`):
   - Set `enable_front_door_profile = true`
   - Set `enable_front_door_endpoint = true`
   - Set `endpoint_name` to a globally unique prefix (max 46 characters)
   - Point `origin_primary_host_name` and `origin_secondary_host_name` to real HTTPS origins you control with valid certificates and a `/healthz` path returning `200 OK` to `HEAD`.
3. Preview and apply:

```bash
terraform plan
terraform apply
```

## Step 3: Mandatory Same-Day Destroy & Cleanup Verification

Immediately after completing your walkthrough, remove every resource so hourly billing stops:

```bash
terraform destroy
```

Verify zero Front Door profiles remain in your resource group:

```bash
az afd profile list --resource-group rg-afd-deepdive-lab --output table
az group exists --name rg-afd-deepdive-lab
```

## Official References

- [Azure Front Door Documentation](https://learn.microsoft.com/en-us/azure/frontdoor/)
- [Azure Front Door Standard & Premium Service Limits](https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits#azure-front-door-standard-and-premium-service-limits)
- [Azure Front Door Pricing](https://azure.microsoft.com/en-us/pricing/details/frontdoor/)
- [HashiCorp Terraform azurerm Provider Documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
