# Azure Load Balancer Insights — Safe-by-Default Lab

Companion Terraform and Azure CLI lab for **Azure Load Balancer Insights: Metrics, Health Signals and Safe Lab**.

## Cost and Production Safety Warning

- **Safe by default:** Every `enable_*` variable in `variables.tf` defaults to `false`, so `terraform init -backend=false`, `terraform validate`, and `terraform plan` create **zero billable Azure resources** unless you explicitly opt in.
- **Dry-run CLI by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints commands until you explicitly run `EXECUTE=1`.
- **Never target production:** Do **not** point Insights diagnostic settings, metric alerts, or CLI scripts from this lab at a production Load Balancer, and do **not** generate production traffic from this lab.
- **Tear down when finished:** Opting into a Standard Load Balancer, Standard Public IP, Log Analytics workspace (`LoadBalancerHealthEvent` / `AllMetrics`), or metric alerts incurs Azure charges. Run `terraform destroy` immediately after validating.

## Files Included

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `azurerm` provider version constraints |
| `variables.tf` | Safe-by-default `enable_*` opt-in flags and probe/retention parameters |
| `main.tf` | Optional VNet, Standard Load Balancer, Log Analytics workspace, Diagnostic Setting (`LoadBalancerHealthEvent` + `AllMetrics`), and documented metric alerts |
| `outputs.tf` | Safe-mode confirmation and optional resource outputs |
| `terraform.tfvars.example` | Example variable file showing all flags set to `false` |
| `cli-walkthrough.sh` | Dry-run (`EXECUTE=0`) Azure CLI walkthrough of official inspection, metric query, diagnostic setting, and flow-log commands |
| `.gitignore` | Excludes Terraform state, local `.tfvars`, secrets, keys, and VM images |

## Quick Local Validation (Zero Azure Resources)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash ./cli-walkthrough.sh
```

## Optional Opt-In Deployment (Dedicated Lab Subscription Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Flip only the `enable_*` flags you want to test (for example `enable_lab_network = true` and `enable_standard_lb = true`).
3. Run `terraform init`, `terraform plan`, and `terraform apply`.
4. Inspect the Load Balancer in the Azure portal under **Insights**, **More Detailed Metrics**, **Metrics**, **Resource health**, and **Diagnostic settings**.
5. Remember official propagation notes:
   - `VipAvailability` (Data Path Availability) requires load balancing rules and healthy backend instances and can take up to **10 minutes** to appear after creation or update.
   - Azure Resource Graph topology updates in the Functional Dependency View can take up to **30 hours**.
6. Clean up all resources when finished:

```bash
terraform destroy
```

## Official Microsoft Learn References

- Using Insights to monitor and configure your Azure Load Balancer: https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-insights
- Standard load balancer diagnostics with metrics, alerts, and resource health: https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-standard-diagnostics
- Monitor Azure Load Balancer: https://learn.microsoft.com/en-us/azure/load-balancer/monitor-load-balancer
- Azure Load Balancer monitoring data reference: https://learn.microsoft.com/en-us/azure/load-balancer/monitor-load-balancer-reference
- Azure Load Balancer health probes: https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-custom-probe-overview
