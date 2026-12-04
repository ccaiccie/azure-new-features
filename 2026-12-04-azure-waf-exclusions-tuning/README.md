# Azure WAF Exclusions and Tuning: Anomaly Scoring, False Positives, and Safe Lab

This lab demonstrates how to configure **Azure Web Application Firewall (WAF) on Application Gateway** tuning controls as code using Terraform (`hashicorp/azurerm`) and the Azure CLI:

- Managed rule set configuration (`Microsoft_DefaultRuleSet` 2.1, with notes on DRS 2.2) in **Detection** mode by default
- Narrow **per-rule exclusions** (`excluded_rule_set` + `rule_group` + `excluded_rules`) versus **global exclusions**
- Single-rule overrides (`rule_group_override` with `action = "Log"`)
- Request body inspection, inspection depth limit, max request body size, and multipart file upload size limits
- Sensitive data protection (**log scrubbing**) to mask secrets and client IPs in WAF logs
- A synthetic, redacted WAF log sample (`sample-waf-log.json`) showing how `transactionId`, `ruleId`, `details.data`, and `action` link a rule match to the anomaly score evaluation

## Safety & Cost Warning

- **Safe by default:** Every `enable_*` variable in `variables.tf` defaults to `false`:
  - `enable_resource_group = false`
  - `enable_waf_policy = false`
  - `enable_exclusions = false`
  - `enable_rule_overrides = false`
  - `enable_log_scrubbing = false`
  - `enable_app_gateway = false`
- Running `terraform apply` with defaults creates **zero Azure resources**.
- **Billable resource warning:** A WAF policy does not inspect live traffic until it is attached to a `WAF_v2` Application Gateway. Enabling `enable_app_gateway = true` creates a **`WAF_v2` Application Gateway**, which bills **per gateway-hour** plus **per capacity unit-hour** (partial hours bill as full hours), plus outbound data transfer and any diagnostic log storage you enable. Prices vary by region and tier — always verify current rates on the official Azure pricing pages before opting in, and run `terraform destroy` immediately after testing.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run) and never runs `az login`.

## Files

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform `>= 1.5.0` and `hashicorp/azurerm ~> 4.0` provider block |
| `variables.tf` | Safe-by-default boolean toggles (`enable_* = false`) and tuning parameters |
| `main.tf` | `azurerm_web_application_firewall_policy` (with dynamic exclusions, overrides, and log scrubbing) plus optional gated `azurerm_application_gateway` (`WAF_v2`) |
| `outputs.tf` | Summary of enabled toggles and resource IDs (null when disabled) |
| `terraform.tfvars.example` | Example variable overrides (all flags `false`) |
| `cli-walkthrough.sh` | Dry-run-by-default (`EXECUTE=0`) official Azure CLI tuning walkthrough |
| `sample-waf-log.json` | Synthetic, redacted `ApplicationGatewayFirewallLog` example using RFC 5737 IPs and placeholder IDs |
| `.gitignore` | Ignores `.terraform/`, state files, `.tfvars`, secrets, keys, and local artifacts |

## Offline Validation (Zero Cloud Resources)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Official Documentation Sources

- [Azure Web Application Firewall overview](https://learn.microsoft.com/en-us/azure/web-application-firewall/overview)
- [Azure WAF on Application Gateway overview](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/ag-overview)
- [CRS and DRS rule groups and rules (anomaly scoring & paranoia levels)](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/application-gateway-crs-rulegroups-rules)
- [WAF exclusion lists](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/application-gateway-waf-configuration)
- [WAF engine on Azure Application Gateway](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/waf-engine)
- [WAF policy overview](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/policy-overview)
- [Per-site and per-URI WAF policies](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/per-site-policies)
- [Create WAF policies for Application Gateway](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/create-waf-policy-ag)
- [Customize WAF rules in the portal](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/application-gateway-customize-waf-rules-portal)
- [Request and file upload size limits](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/application-gateway-waf-request-size-limits)
- [Resource logs for Azure WAF](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/web-application-firewall-logs)
- [Application Gateway WAF metrics](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/application-gateway-waf-metrics)
- [Sensitive data protection (log scrubbing)](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/waf-sensitive-data-protection)
- [Best practices for Azure WAF on Application Gateway](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/best-practices)
- [Custom WAF rules overview](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/custom-waf-rules-overview)
- [Azure CLI: waf-policy](https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/waf-policy?view=azure-cli-latest)
- [Azure CLI: managed-rule exclusion](https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/waf-policy/managed-rule/exclusion?view=azure-cli-latest)
- [Azure CLI: managed-rule exclusion rule-set](https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/waf-policy/managed-rule/exclusion/rule-set?view=azure-cli-latest)
- [Azure CLI: managed-rule rule-set](https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/waf-policy/managed-rule/rule-set?view=azure-cli-latest)
- [Azure CLI: policy-setting](https://learn.microsoft.com/en-us/cli/azure/network/application-gateway/waf-policy/policy-setting?view=azure-cli-latest)
- [Azure Web Application Firewall pricing](https://azure.microsoft.com/en-us/pricing/details/web-application-firewall/)
- [Azure Application Gateway pricing](https://azure.microsoft.com/en-us/pricing/details/application-gateway/)
- [Terraform azurerm_web_application_firewall_policy](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/web_application_firewall_policy)
- [Terraform azurerm_application_gateway](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_gateway)
