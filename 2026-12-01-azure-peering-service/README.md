# Azure Peering Service — Safe-by-Default Terraform & Azure CLI Lab

This companion lab demonstrates how to plan, validate, and structure an **Azure Peering Service** deployment using Terraform (`azurerm` + `Azure/azapi`) and the Azure CLI (`az peering service`) with **zero billable resources created by default**.

> **Cost and Safety Warning:** Do **not** attach this lab to a production partner circuit or advertise real production IPv4 prefixes. Every `enable_*` variable defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run only). You will create zero Azure resources unless you explicitly opt in.

## What Azure Peering Service Is (and Is Not)

Per the official Microsoft Learn documentation:
- **Azure Peering Service** is an IP service that uses the **public internet** in partnership with participating ISPs, IXPs, and SDCI providers to provide reliable, cold-potato-routed public connectivity to Microsoft cloud services (such as Microsoft 365, Dynamics 365, SaaS services, and Azure).
- It is **not** a private connectivity product like **Azure ExpressRoute** or **Azure VPN Gateway**.
- It is **not** **Azure Virtual Network peering** (which connects Azure VNets privately).
- It is **not** compatible with **Internet Routing Preference** on public IPs (the two approaches conflict and cannot be used together).

## Why This Lab Uses `Azure/azapi` + Azure CLI

The HashiCorp `azurerm` provider does not currently expose a native `azurerm_peering_service` resource. To model Azure Peering Service declaratively in Terraform while staying aligned with official ARM/Bicep schemas, this lab uses:
- `hashicorp/azurerm` for the optional resource group (`azurerm_resource_group`),
- `Azure/azapi` for the official ARM resource types:
  - `Microsoft.Peering/peeringServices@2025-05-01`
  - `Microsoft.Peering/peeringServices/prefixes@2025-05-01`
- `cli-walkthrough.sh` (`EXECUTE=0` by default) for subscription feature registration (`AllowPeeringService`), resource provider registration (`Microsoft.Peering`), partner/location discovery, creation, inspection, and cleanup.

## Files in This Lab

- `versions.tf` — Terraform and provider constraints (`hashicorp/azurerm` and `Azure/azapi`)
- `variables.tf` — All `enable_*` opt-in gates (default `false`) and Peering Service parameters
- `main.tf` — Gated resource group, Peering Service connection, and prefix child resource
- `outputs.tf` — Safe-mode indicator and resource IDs
- `terraform.tfvars.example` — Template using RFC 5737 documentation prefix `203.0.113.0/24`
- `cli-walkthrough.sh` — Dry-run (`EXECUTE=0`) Azure CLI command walkthrough
- `.gitignore` — Excludes Terraform state, local `.tfvars`, secrets, and `.terraform/`

## Quick Validation (Zero Cloud Resources)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

Running `terraform plan` against an authenticated Azure subscription with the default variables plans **0 to add, 0 to change, 0 to destroy**.

## Official Microsoft Learn References

- [Azure Peering Service Overview](https://learn.microsoft.com/en-us/azure/peering-service/about)
- [Azure Peering Service Documentation](https://learn.microsoft.com/en-us/azure/peering-service/)
- [Azure Peering Service FAQ](https://learn.microsoft.com/en-us/azure/peering-service/faq)
- [Peering Service Connection](https://learn.microsoft.com/en-us/azure/peering-service/connection)
- [Azure Peering Service Prefix Requirements](https://learn.microsoft.com/en-us/azure/peering-service/peering-service-prefix-requirements)
- [Manage Peering Service with Azure Portal](https://learn.microsoft.com/en-us/azure/peering-service/azure-portal)
- [Manage Peering Service with Azure CLI](https://learn.microsoft.com/en-us/azure/peering-service/cli)
- [Access Peering Service Connection Telemetry](https://learn.microsoft.com/en-us/azure/peering-service/connection-telemetry)
- [ARM/Bicep: Microsoft.Peering/peeringServices](https://learn.microsoft.com/en-us/azure/templates/microsoft.peering/peeringservices)
- [ARM/Bicep: Microsoft.Peering/peeringServices/prefixes](https://learn.microsoft.com/en-us/azure/templates/microsoft.peering/peeringservices/prefixes)
