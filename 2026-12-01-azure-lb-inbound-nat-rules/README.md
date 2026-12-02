# Azure Load Balancer Inbound NAT Rules — Safe-by-Default Lab

This lab demonstrates **Azure Load Balancer Inbound NAT Rules** (both **V1 single-VM 1:1 port mapping** and **V2 backend-pool port-range mapping**) using Terraform and the Azure CLI, strictly aligned with the official Microsoft Learn documentation.

> **Cost and Safety Warning:** Do **not** attach this lab to a production Load Balancer or expose a production virtual machine through an inbound NAT rule. All `enable_*` flags in Terraform default to `false` (zero billable resources created on `terraform apply`), and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run only). If you opt in inside an isolated sandbox subscription, replace `allowed_source_cidr` with your own `/32` public IP and run `terraform destroy` as soon as you finish testing.

## Repository Target

Intended public location: `ccaiccie/azure-new-features/2026-12-01-azure-lb-inbound-nat-rules`

## Files in This Lab

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.5.0` and `hashicorp/azurerm ~> 4.0` provider block |
| `variables.tf` | Opt-in `enable_*` flags (all default `false`) and port/CIDR settings |
| `main.tf` | Standard Load Balancer, NSG, Backend Pool, Inbound NAT Rule V1 & V2, and optional sample VM |
| `outputs.tf` | Safe-by-default status, frontend IP, rule summaries, and example SSH command |
| `terraform.tfvars.example` | Safe starter values (`enable_* = false`, RFC 5737 documentation IP) |
| `cli-walkthrough.sh` | Official Azure CLI commands (`EXECUTE=0` dry-run by default) |
| `.gitignore` | Blocks Terraform state, local `.tfvars`, keys, `vm/`, and `.vhdx` files |

## Validate Locally Without Creating Azure Resources

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Optional Sandbox Deployment (Opt-In Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Authenticate to an **isolated sandbox subscription** (`az login`).
3. Set `allowed_source_cidr` to your own `/32` public IP address.
4. Flip only the `enable_*` flags you want to test to `true` (and provide `ssh_public_key` if enabling `enable_sample_vm`).
5. Review the plan before applying:
   ```bash
   terraform plan
   terraform apply
   ```
6. Tear down all resources immediately after testing:
   ```bash
   terraform destroy
   ```

## Azure CLI Walkthrough (Dry-Run by Default)

```bash
bash cli-walkthrough.sh
```

To execute against an existing sandbox Load Balancer, review the environment variables at the top of `cli-walkthrough.sh` and opt in explicitly:

```bash
EXECUTE=1 RESOURCE_GROUP=rg-lb-inbound-nat-lab LB_NAME=lb-inbound-nat-lab bash cli-walkthrough.sh
```

## Official Microsoft Learn Sources

- Inbound NAT rules: https://learn.microsoft.com/en-us/azure/load-balancer/inbound-nat-rules
- Manage inbound NAT rules for Azure Load Balancer: https://learn.microsoft.com/en-us/azure/load-balancer/manage-inbound-nat-rules
- What is Azure Load Balancer: https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-overview
- Tutorial: Create a single virtual machine inbound NAT rule: https://learn.microsoft.com/en-us/azure/load-balancer/tutorial-load-balancer-port-forwarding-portal
- Azure Load Balancer components: https://learn.microsoft.com/en-us/azure/load-balancer/components
- Azure Load Balancer SKUs: https://learn.microsoft.com/en-us/azure/load-balancer/skus
- Azure subscription and service limits: https://learn.microsoft.com/en-us/azure/azure-resource-manager/management/azure-subscription-service-limits
