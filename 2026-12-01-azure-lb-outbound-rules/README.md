# Azure Load Balancer Outbound Rules — Safe-by-Default Lab

> **Cost & Safety Warning:** Do **not** attach this lab to a production load balancer or modify production outbound SNAT rules. Every `enable_*` flag in Terraform defaults to `false`, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode), so nothing billable is deployed unless you explicitly opt in. Always tear down any opted-in lab resources immediately after testing.

## What This Lab Covers

This lab demonstrates the official Azure Load Balancer outbound rules workflow documented on Microsoft Learn:

1. **Private-by-default virtual network foundation** (`default_outbound_access_enabled = false` on the subnet).
2. **Public Standard Load Balancer** with a Standard static Public IP (and an optional Public IP Prefix for scaling SNAT ports at 64,000 ephemeral ports per IP).
3. **Explicit Outbound Rule** (`azurerm_lb_outbound_rule`) configuring:
   - `allocated_outbound_ports` (multiples of 8, or `0` for default port allocation)
   - `protocol` (`All`, `Tcp`, or `Udp`; ICMP is not supported for Load Balancer outbound NAT)
   - `idle_timeout_in_minutes` (`4` to `120` minutes; default `4`)
   - `enable_tcp_reset` (`true` to send bidirectional TCP RST on idle timeout)
4. **Inbound Load-Balancing Rule with `disable_outbound_snat = true`** (optional) so an outbound rule can explicitly govern SNAT parameters on a shared frontend IP.
5. **Azure CLI Walkthrough (`cli-walkthrough.sh`)** showing the exact `az network lb outbound-rule` commands in safe dry-run mode (`EXECUTE=0`).

## Files

- `versions.tf` — Terraform and `hashicorp/azurerm` provider version constraints.
- `variables.tf` — Safe-by-default opt-in flags (`enable_* = false`) and SNAT tuning inputs with validation rules.
- `main.tf` — Resource Group, VNet, private subnet, Standard Public IP / optional prefix, Standard Load Balancer, NIC-based backend pool, optional inbound rule with `disable_outbound_snat = true`, and outbound rule.
- `outputs.tf` — Summary of enabled flags, expected SNAT port calculation, and resource IDs when opted in.
- `terraform.tfvars.example` — Sample non-production variable values (all `enable_*` flags set to `false`).
- `cli-walkthrough.sh` — Dry-run (`EXECUTE=0`) Azure CLI script for inspecting and creating outbound rules.
- `.gitignore` — Excludes Terraform state, local `.terraform/` caches, secrets, and VM disk artifacts.

## Quick Start (Zero-Cost Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To preview a zero-resource plan (with all `enable_*` flags still `false`):

```bash
cp terraform.tfvars.example terraform.tfvars
terraform plan
```

To run the Azure CLI walkthrough in dry-run mode (prints commands without executing them):

```bash
bash cli-walkthrough.sh
```

## Opting In (Creates Billable Azure Resources)

Only in an isolated non-production lab subscription:

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `enable_lab_foundation = true`, `enable_load_balancer = true`, and `enable_outbound_rule = true` (plus optional flags as needed).
3. Run `terraform plan` and inspect every resource before running `terraform apply`.
4. When finished, run `terraform destroy` to remove all lab resources and stop billing.

## Official Microsoft Learn References

- [Outbound Rules for Azure Load Balancer](https://learn.microsoft.com/en-us/azure/load-balancer/outbound-rules)
- [Source Network Address Translation (SNAT) for outbound connections](https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-outbound-connections)
- [What is Azure Load Balancer?](https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-overview)
- [Azure Load Balancer SKUs](https://learn.microsoft.com/en-us/azure/load-balancer/skus)
- [Backend Pool Management](https://learn.microsoft.com/en-us/azure/load-balancer/backend-pool-management)
- [What Is Azure NAT Gateway?](https://learn.microsoft.com/en-us/azure/nat-gateway/nat-overview)
- [Azure CLI: az network lb outbound-rule](https://learn.microsoft.com/en-us/cli/azure/network/lb/outbound-rule?view=azure-cli-latest)
