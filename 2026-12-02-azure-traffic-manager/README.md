# Azure Traffic Manager Safe-by-Default Lab

This lab demonstrates how a network technician plans, structures, and validates an Azure Traffic Manager deployment using Terraform and the Azure CLI, strictly following the official Microsoft Learn documentation.

## Cost and Safety Warning

**Do not create Traffic Manager profiles, endpoints, or other billable Azure resources unless you intentionally opt in.**

- Every `enable_*` flag in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero billable resources**.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode) and only prints the Azure CLI commands without executing them.

## What This Lab Models

1. **Resource Group** (`enable_resource_group = false`) — logical container for the Traffic Manager profiles.
2. **Primary Traffic Manager Profile** (`enable_traffic_manager_profile = false`) — global DNS-based profile (`*.trafficmanager.net`) with configurable routing method (`Priority`, `Weighted`, `Performance`, `Geographic`, `MultiValue`, or `Subnet`), DNS TTL, and HTTP/HTTPS/TCP endpoint monitoring settings.
3. **External Endpoints** (`enable_external_endpoints = false`) — two example RFC 5737 / `example.com` external endpoints demonstrating Priority or Weighted routing and custom monitor headers.
4. **Nested Child Profile** (`enable_nested_profile = false`) — optional child profile wired to the parent with `min_child_endpoints` to demonstrate combining routing methods (for example, `Performance` parent with `Weighted` or `Priority` child).

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.5.0`
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) (optional, for the CLI walkthrough)
- An Azure subscription only if you choose to opt in by flipping `enable_*` flags to `true`

## Quick Validation (Zero Cost, No Azure Login Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Safe CLI Walkthrough (Dry-Run by Default)

```bash
bash ./cli-walkthrough.sh
```

To review what commands would run against a live subscription, inspect the printed output first. Only set `EXECUTE=1` if you intentionally want to provision billable resources in your own Azure subscription, and delete the resource group immediately after testing.

## Official Microsoft Learn Sources

- What is Traffic Manager: https://learn.microsoft.com/en-us/azure/traffic-manager/traffic-manager-overview
- How Traffic Manager works: https://learn.microsoft.com/en-us/azure/traffic-manager/traffic-manager-how-it-works
- Traffic Manager routing methods: https://learn.microsoft.com/en-us/azure/traffic-manager/traffic-manager-routing-methods
- Traffic Manager endpoint types: https://learn.microsoft.com/en-us/azure/traffic-manager/traffic-manager-endpoint-types
- Traffic Manager endpoint monitoring: https://learn.microsoft.com/en-us/azure/traffic-manager/traffic-manager-monitoring
- Nested Traffic Manager profiles: https://learn.microsoft.com/en-us/azure/traffic-manager/traffic-manager-nested-profiles
- Quickstart, create a Traffic Manager profile: https://learn.microsoft.com/en-us/azure/traffic-manager/quickstart-create-traffic-manager-profile
- Traffic Manager FAQs: https://learn.microsoft.com/en-us/azure/traffic-manager/traffic-manager-faqs
- Performance considerations: https://learn.microsoft.com/en-us/azure/traffic-manager/traffic-manager-performance-considerations
- ARM template, Traffic Manager profiles: https://learn.microsoft.com/en-us/azure/templates/microsoft.network/trafficmanagerprofiles
