# Azure Network Watcher Next Hop — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Azure Network Watcher Next Hop**. It models the official Microsoft Learn routing diagnostic topology (a virtual network, a workload subnet, an optional custom route table overriding `0.0.0.0/0` to a `VirtualAppliance`, and optional test VMs) together with an Azure CLI walkthrough.

## Cost and Safety Warning

- **Zero billable resources by default:** Every `enable_*` flag in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **0 resources**.
- **Dry-run CLI by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints the documented Azure CLI commands without executing them.
- **No public IPs:** Even if you opt in with `enable_test_vms = true`, the lab does not allocate public IP addresses or open RDP/SSH to the internet.
- **Clean up promptly:** If you opt in and deploy Azure resources, run `terraform destroy` immediately after finishing your tests to avoid ongoing VM or disk charges.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.5.0` and `hashicorp/azurerm` `~> 4.0` provider block |
| `variables.tf` | Opt-in `enable_*` flags (all `false` by default) and lab parameters |
| `main.tf` | Conditional VNet, subnet, custom UDR (`0.0.0.0/0` -> `VirtualAppliance` `10.0.0.5`), and optional test VMs |
| `outputs.tf` | Safe-by-default summary, route table ID, and sample `az network watcher show-next-hop` command |
| `terraform.tfvars.example` | Example variable values with all `enable_*` flags set to `false` |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) script covering `az network watcher show-next-hop` and effective routes |
| `.gitignore` | Excludes Terraform state, `.tfvars`, keys, and VM disk files |

## Validate Locally (No Cloud Account Required)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Optional Opt-In Deployment

Only if you want to test against your own Azure subscription:

1. Copy `terraform.tfvars.example` to `terraform.tfvars` (git-ignored).
2. Set `enable_network_foundation = true` and `enable_test_vms = true` (plus `TF_VAR_admin_ssh_public_key`) to test baseline system routes (`Internet`, `VirtualNetwork`, `None`).
3. Run `EXECUTE=1 bash cli-walkthrough.sh` to observe `System Route` results.
4. Set `enable_route_table_demo = true` and apply to attach the `0.0.0.0/0 -> VirtualAppliance (10.0.0.5)` UDR.
5. Re-run `EXECUTE=1 bash cli-walkthrough.sh` to observe the route table ID replacing `System Route`.
6. Tear down everything with `terraform destroy`.

## Official Microsoft Learn Sources

- [Next hop overview](https://learn.microsoft.com/en-us/azure/network-watcher/next-hop-overview)
- [Diagnose a virtual machine network routing problem](https://learn.microsoft.com/en-us/azure/network-watcher/diagnose-vm-network-routing-problem)
- [What is Azure Network Watcher?](https://learn.microsoft.com/en-us/azure/network-watcher/network-watcher-overview)
- [Virtual network traffic routing](https://learn.microsoft.com/en-us/azure/virtual-network/virtual-networks-udr-overview)
- [az network watcher show-next-hop (Azure CLI)](https://learn.microsoft.com/en-us/cli/azure/network/watcher?view=azure-cli-latest#az-network-watcher-show-next-hop)
