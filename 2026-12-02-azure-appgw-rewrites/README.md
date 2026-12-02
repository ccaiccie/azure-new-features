# Azure Application Gateway HTTP Header and URL Rewrites — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Azure Application Gateway HTTP Header and URL Rewrites**. It demonstrates how to define rewrite rule sets, request and response header rewrites, URL path and query-string rewrites, server variables, regex capture groups, and conditions using Terraform and the Azure CLI, strictly following the official Microsoft Learn documentation.

## Cost and Safety Warning

- **Never attach this lab to a production Application Gateway or modify production rewrite rules.**
- Every `enable_*` flag in `variables.tf` defaults to `false`. Running `terraform apply` with default values creates **zero billable Azure resources**.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode) and only prints commands unless you explicitly pass `EXECUTE=1` against an isolated lab resource group.
- If you opt in to deploying an Application Gateway v2 (`Standard_v2` or `WAF_v2`), Azure charges hourly and capacity-unit fees while it runs. Destroy the lab (`terraform destroy`) as soon as you finish testing.

## What Is Included

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `hashicorp/azurerm` provider constraints. |
| `variables.tf` | Safe-by-default flags (`enable_lab_network`, `enable_app_gateway`, `enable_path_based_reroute`) and SKU validation (`Standard_v2` / `WAF_v2`). |
| `main.tf` | Conditional lab VNet, dedicated Application Gateway subnet, Static Standard Public IP, and Application Gateway v2 with a 3-rule `rewrite_rule_set`. |
| `outputs.tf` | Reports deployment mode (`safe_dry_run_zero_resources` by default) and resource names when opted in. |
| `terraform.tfvars.example` | Safe starter variable file with all opt-in flags set to `false`. |
| `cli-walkthrough.sh` | Dry-run-by-default Azure CLI walkthrough covering `rewrite-rule set`, `rewrite-rule`, and `rewrite-rule condition`. |
| `.gitignore` | Keeps Terraform state, `.terraform/`, local `.tfvars`, secrets, keys, and VM images out of Git. |

## Rewrite Rules Demonstrated in `main.tf`

1. **Rule 1 (`add-security-headers`, sequence `100`):** Adds `Strict-Transport-Security` and `X-Content-Type-Options` response headers and deletes the `Server` response header (empty value).
2. **Rule 2 (`strip-xff-port`, sequence `110`):** Rewrites the `X-Forwarded-For` request header using `{var_add_x_forwarded_for_proxy}` to remove port information.
3. **Rule 3 (`rewrite-article-url`, sequence `120`):** Matches `var_uri_path` against `.*article/(.*)/(.*)` (case-insensitive) and rewrites the path to `/article.aspx` and the query string to `id={var_uri_path_1}&title={var_uri_path_2}`. Sets `reroute` (`Re-evaluate path map`) to `true` only when `enable_path_based_reroute = true`.

## Safe Quickstart (Zero Billable Resources)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

To inspect what would be created if you opt in later, copy `terraform.tfvars.example` to `terraform.tfvars`, keep or edit the flags carefully, authenticate with `az login`, and run `terraform plan`.

## Verification in Access Logs

Per the official Microsoft Learn documentation, after testing a URL rewrite against an opted-in lab gateway, compare these two fields in Application Gateway access logs:

- `originalRequestUriWithArgs` — the original request URL before rewrite.
- `requestUri` — the URL after the rewrite operation on Application Gateway.

## Official Microsoft Learn References

- Rewrite HTTP headers and URL with Azure Application Gateway: https://learn.microsoft.com/en-us/azure/application-gateway/rewrite-http-headers-url
- Rewrite HTTP request and response headers in portal - Azure Application Gateway: https://learn.microsoft.com/en-us/azure/application-gateway/rewrite-http-headers-portal
- Rewrite URL and query string with Azure Application Gateway - Azure portal: https://learn.microsoft.com/en-us/azure/application-gateway/rewrite-url-portal
- az network application-gateway rewrite-rule: https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/rewrite-rule?view=azure-cli-latest
- az network application-gateway rewrite-rule condition: https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/rewrite-rule/condition?view=azure-cli-latest
- az network application-gateway rewrite-rule set: https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/rewrite-rule/set?view=azure-cli-latest
- What is Azure Application Gateway: https://learn.microsoft.com/en-us/azure/application-gateway/overview
- Application gateway components: https://learn.microsoft.com/en-us/azure/application-gateway/application-gateway-components
