# Azure Load Balancer Health Probes — Safe-by-Default Lab

This lab demonstrates how to define, inspect, update, and remove **Azure Load Balancer health probes** (`TCP`, `HTTP`, and `HTTPS`) using Terraform and the Azure CLI, strictly following the official Microsoft Learn documentation.

> **Cost and Safety Warning:**
> - **Do NOT attach this lab to a production Load Balancer or modify production health probes.**
> - Every `enable_*` flag in Terraform defaults to `false`, so `terraform apply` creates **zero billable resources** unless you explicitly opt in.
> - `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode) and prints commands without executing them unless you set `EXECUTE=1`.
> - Standard Azure Load Balancer and Standard Public IP addresses are billed resources once enabled; always run `terraform destroy` when finished testing in a sandbox subscription.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `azurerm` provider version constraints |
| `variables.tf` | Safe-by-default `enable_*` opt-in switches and validated probe settings |
| `main.tf` | Sandbox Resource Group, Standard Public IP, Standard Load Balancer, Backend Pool, TCP/HTTP/HTTPS probes, and optional Load Balancing Rule |
| `outputs.tf` | Safe outputs returning `null` when resources are disabled |
| `terraform.tfvars.example` | Example variable file with all `enable_*` flags set to `false` |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) `az network lb probe` command walkthrough |
| `.gitignore` | Excludes state files, secrets, keys, and local VM artifacts |

## Offline Validation (Zero Cost)

Validate formatting and configuration syntax without touching Azure:

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

Preview the CLI commands in dry-run mode:

```bash
bash cli-walkthrough.sh
```

## Optional Sandbox Deployment

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. In a dedicated **non-production** Azure subscription, set `enable_lab = true` and enable only the probe flags you want to test (for example, `enable_http_probe = true` and `enable_lb_rule = true`).
3. Review the execution plan with `terraform plan` before running `terraform apply`.
4. When finished, destroy all sandbox resources with `terraform destroy`.

## Key Official Reminders

- Health probes originate from `168.63.129.16` (IPv4) or `fe80::1234:5678:9abc` (IPv6). Keep the `AzureLoadBalancer` service tag allowed in NSGs and allow `168.63.129.16` in guest OS firewalls.
- Standard Load Balancer supports `TCP`, `HTTP`, and `HTTPS` probes. Basic Load Balancer was retired on September 30, 2025.
- HTTP probes do not support probing ports `19, 21, 25, 70, 110, 119, 143, 220, 993`.
- A health probe must be referenced by at least one load-balancing rule (`Used by`) to take effect.

## Official Microsoft Learn References

- [Azure Load Balancer health probes](https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-custom-probe-overview)
- [Manage health probes for Azure Load Balancer (Azure portal)](https://learn.microsoft.com/en-us/azure/load-balancer/manage-probes-how-to)
- [What is Azure Load Balancer?](https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-overview)
- [Azure Load Balancer SKUs](https://learn.microsoft.com/en-us/azure/load-balancer/skus)
- [Azure Load Balancer algorithm](https://learn.microsoft.com/en-us/azure/load-balancer/concepts)
- [Load Balancer Diagnostics](https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-standard-diagnostics)
- [az network lb probe](https://learn.microsoft.com/en-us/cli/azure/network/lb/probe?view=azure-cli-latest)
