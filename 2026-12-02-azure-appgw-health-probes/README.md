# Azure Application Gateway Health Probes — Safe-by-Default Lab

> **Cost and Safety Warning:** Never attach this lab to a production Application Gateway or modify production health probes. All `enable_*` Terraform flags default to `false` so `terraform apply` creates zero billable resources unless you explicitly opt in, and `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run).

## What This Lab Demonstrates

- A **Standard_v2** Azure Application Gateway layout with a dedicated subnet (`snet-appgw`), NSG rules for `GatewayManager` (`TCP 65200-65535`) and `AzureLoadBalancer`, and a Standard static public IP.
- A **custom HTTP health probe** (`probe` block) configured with custom `host`, `path` (`/healthz`), v2-only custom `port` (`8080`), `interval` (`30s`), `timeout` (`30s`), `unhealthy_threshold` (`3`), `minimum_servers` (`0`), and `match` status code range (`200-399`).
- Association of the custom probe with `backend_http_settings` and binding through `request_routing_rule` to `http_listener` and `backend_address_pool`, matching the official documentation requirement that a custom probe only monitors a backend pool when its backend setting is associated with a listener via a routing rule.
- An Azure CLI dry-run walkthrough (`cli-walkthrough.sh`) covering `az network application-gateway probe` (`list`, `create`, `show`, `delete`), `http-settings update --probe`, and `az network application-gateway show-backend-health`.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.6.0` and `hashicorp/azurerm ~> 4.0` provider block |
| `variables.tf` | Safe-by-default `enable_*` flags (all `false`) and documented probe variables |
| `main.tf` | Isolated VNet, dedicated AppGW subnet, NSG, static PIP, and `Standard_v2` Application Gateway with custom probe |
| `outputs.tf` | Deployment mode indicator and planned probe summary |
| `terraform.tfvars.example` | Example variable file with all `enable_*` flags set to `false` |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) Azure CLI probe and backend-health walkthrough |
| `.gitignore` | Excludes Terraform state, local `.tfvars`, keys, certificates, and VM images |

## Quick Validation (Zero Billable Resources)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Optional Opt-In Deployment

Only run in an isolated non-production Azure subscription and tear down immediately when finished:

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars to set enable_resource_group, enable_network,
# and enable_application_gateway = true, and supply your lab backend IPs.
terraform init
terraform plan
terraform apply
# When done:
terraform destroy
```

## Official Microsoft Learn References

- [Health monitoring overview for Azure Application Gateway](https://learn.microsoft.com/en-us/azure/application-gateway/application-gateway-probe-overview)
- [Backend health - Azure Application Gateway](https://learn.microsoft.com/en-us/azure/application-gateway/application-gateway-backend-health)
- [Azure Application Gateway Backend Settings configuration](https://learn.microsoft.com/en-us/azure/application-gateway/configuration-http-settings)
- [az network application-gateway probe](https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/probe?view=azure-cli-latest)
