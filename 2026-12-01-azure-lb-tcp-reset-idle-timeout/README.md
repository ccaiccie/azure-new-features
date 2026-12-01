# Azure Load Balancer TCP Reset and Idle Timeout — Safe-by-Default Lab

This lab demonstrates how to configure and verify **TCP Reset on Idle** and **Configurable TCP Idle Timeout** on an **Azure Standard Load Balancer** using Terraform and Azure CLI, strictly following the official Microsoft Learn documentation.

## Cost and Safety Warning

- **Do not** change TCP reset or idle-timeout settings on a production load balancer from this lab, and **do not** point this lab at production backends.
- Every `enable_*` flag in `variables.tf` defaults to `false`, so running `terraform plan` or `terraform apply` out of the box creates **zero billable resources**.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode) and only prints commands until you explicitly set `EXECUTE=1` against an isolated non-production lab.
- If you opt in to deploy resources, Azure Standard Load Balancer and Standard Public IP addresses incur Azure charges. Destroy your lab resources (`terraform destroy`) when finished.

## Official Behavior Summary (Microsoft Learn)

- **Default behavior:** Azure Load Balancer silently drops flows when the idle timeout expires.
- **With TCP Reset enabled:** Standard Load Balancer sends bidirectional TCP RST packets to both client and server endpoints at idle timeout (for TCP connections in `ESTABLISHED` state).
- **Configurable idle timeout ranges (Standard SKU):**
  - Load-balancing rules: `4` to `100` minutes (default `4` minutes)
  - Inbound NAT rules: `4` to `100` minutes (default `4` minutes)
  - Outbound rules: `4` to `120` minutes (default `4` minutes)
- **Retired Basic SKU:** Retired September 30, 2025; supported up to 60 minutes and did not support TCP reset configuration.
- **Order of precedence:**
  - Inbound: the load balancer frontend IP idle timeout takes precedence over a differing load-balancing rule or inbound NAT rule idle timeout.
  - Outbound: an outbound rule idle timeout overrides the locked 4-minute public IP outbound timeout, while an Azure NAT Gateway always takes precedence over load balancer outbound rules.
- **Documented limitations:**
  - TCP reset is sent only during a TCP connection in `ESTABLISHED` state.
  - Idle timeout is not supported for UDP load-balancing rules.
  - TCP reset is not supported for internal Load Balancer HA Ports rules with an NVA in the path (workaround: outbound rule with TCP reset from the NVA).
  - TCP idle timeout is not supported for internal Load Balancer HA Ports rules when a UDR forwards traffic to the internal Load Balancer.

## Files in This Lab

- `versions.tf` — Terraform and `hashicorp/azurerm` provider constraints
- `variables.tf` — All `enable_*` flags defaulting to `false` plus range validation matching official docs
- `main.tf` — Optional Standard Load Balancer, frontend Public IPs, LB rule, Inbound NAT rule, and Outbound rule
- `outputs.tf` — Safe summary outputs showing configured values even in zero-resource default mode
- `terraform.tfvars.example` — Template for opting into an isolated non-production lab
- `cli-walkthrough.sh` — Safe dry-run (`EXECUTE=0`) Azure CLI inspection and update walkthrough
- `.gitignore` — Prevents committing state files, secrets, keys, or VM artifacts

## Validate Safely (Zero Azure Resources Created)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

## Run the Azure CLI Dry-Run Walkthrough

```bash
bash cli-walkthrough.sh
```

To run against an isolated non-production lab you created:

```bash
EXECUTE=1 RG="rg-lab-alb-tcpreset-demo" LB_NAME="lab-alb-tcprst-lb" bash cli-walkthrough.sh
```

## Official Microsoft Learn References

- Load Balancer TCP Reset and Idle Timeout: https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-tcp-reset
- Configure TCP reset and idle timeout for Azure Load Balancer: https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-tcp-idle-timeout
- What is Azure Load Balancer?: https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-overview
