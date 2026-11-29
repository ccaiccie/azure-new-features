# Azure Application Gateway WAF v2 Lab: Rate Limit Rules, JavaScript Challenge (Preview), and Bot Protection

Practice lab for **Azure Web Application Firewall on Azure Application Gateway (`WAF_v2`)**. This Terraform (`azurerm`) and Azure CLI lab builds a resource group, VNet, WAF policy in **Detection** mode (with `OWASP 3.2`, `Microsoft_BotManagerRuleSet 1.1`, one **Rate Limit** custom rule, and one **JavaScript Challenge** custom rule), and an opt-in `WAF_v2` Application Gateway with diagnostic logging and a simple free-tier lab backend.

> **COST WARNING:** Azure Application Gateway `WAF_v2` bills per **gateway-hour** and per **capacity unit-hour** until the gateway is deleted, and partial hours are billed as full hours. By default, `deploy_application_gateway` is set to `false` so `terraform apply` does **not** create the billable Application Gateway, Public IP, or Log Analytics workspace unless you explicitly opt in. Always run `terraform destroy` immediately after finishing your lab session.

## Architecture Overview

- **Resource Group**: `rg-appgw-waf-lab`
- **Virtual Network**: `10.60.0.0/16` with dedicated `snet-appgw` (`10.60.1.0/24`) and `snet-backend` (`10.60.2.0/24`) subnets
- **WAF Policy** (`azurerm_web_application_firewall_policy`):
  - Starts in **`Detection`** mode (`var.waf_mode = "Detection"`)
  - Managed rule sets: `OWASP` `3.2` (latest WAF engine, required for rate limit rules) + `Microsoft_BotManagerRuleSet` `1.1`
  - Custom rule 1 (priority `10`): `RateLimitLoginByClientIP` — `RateLimitRule`, `OneMin` sliding window, threshold `100` requests, grouped by `ClientAddr`, matching `RequestUri` beginning with `/login`
  - Custom rule 2 (priority `20`): `JSChallengePortalPage` — `MatchRule`, action `JSChallenge` (**Preview** on Application Gateway), matching `RequestUri` beginning with `/portal`, cookie lifetime `30` minutes (`appgw_azwaf_jsclearance`, configurable 5–1440 minutes)
- **Opt-In Billable Components** (`deploy_application_gateway = true`):
  - Standard Static Public IP
  - `WAF_v2` Application Gateway (`autoscale_configuration` min `0`, max `2`) associated with the WAF policy
  - Free-tier Linux App Service (`F1`) simple lab backend
  - Log Analytics workspace + Diagnostic Setting (`ApplicationGatewayAccessLog` and `ApplicationGatewayFirewallLog`)

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.6.0`
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) logged in (`az login`) with a lab subscription selected (`az account set --subscription "<SUBSCRIPTION>"`)

## Step 1: Safe Dry Run (Default — No Billable Gateway Created)

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
```

With the default `deploy_application_gateway = false`, Terraform plans only the Resource Group, VNet, subnets, and WAF Policy (WAF policies are included with `WAF_v2` at no additional cost).

## Step 2: Opt In to Deploy the WAF_v2 Application Gateway

Edit `terraform.tfvars` and change:

```hcl
deploy_application_gateway = true
```

Then apply:

```bash
terraform apply
```

Note the `application_gateway_public_ip` output. Give Azure Monitor 5–10 minutes to begin streaming `ApplicationGatewayFirewallLog` entries into the Log Analytics workspace.

## Step 3: Verify in Detection Mode Using KQL

Open the Log Analytics workspace (`wafdemo-law`) in the Azure portal, select **Logs**, and run:

```kql
AzureDiagnostics
| where Category == "ApplicationGatewayFirewallLog"
| project TimeGenerated, clientIp_s, requestUri_s, ruleSetType_s, ruleId_s, action_s, message_s
| order by TimeGenerated desc
| take 50
```

Look for:
- **Rate limit matches**: `ruleId_s` or rule name matching `RateLimitLoginByClientIP` with `action_s == "Detected"` in Detection mode (or `"Blocked"` in Prevention mode).
- **JavaScript challenge events**: `JSChallengeIssued`, `JSChallengePass`, `JSChallengeValid`, or `JSChallengeBlock`.
- **Bot protection events**: `ruleSetType_s == "MicrosoftBotProtection"` (for example, `message_s == "IPReputationTriggered"`).

## Step 4: Tune and Switch to Prevention Mode

Once you confirm legitimate traffic is not falsely matched (and that no AJAX/API endpoints are hitting the JavaScript challenge rule), update `terraform.tfvars`:

```hcl
waf_mode = "Prevention"
```

Run `terraform apply` and re-test.

## Step 5: Teardown (Required to Stop Billing)

Destroy every resource immediately when done:

```bash
terraform destroy
```

Verify no Application Gateway remains in the resource group:

```bash
az network application-gateway list --resource-group rg-appgw-waf-lab --output table
```

If you want to remove the entire resource group via Azure CLI as a fallback:

```bash
az group delete --name rg-appgw-waf-lab --yes --no-wait
```

## Official Sources

- [What is Azure Web Application Firewall on Azure Application Gateway?](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/ag-overview)
- [Rate limiting for Azure Web Application Firewall on Azure Application Gateway](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/rate-limiting-overview)
- [Azure Web Application Firewall JavaScript challenge](https://learn.microsoft.com/en-us/azure/web-application-firewall/waf-javascript-challenge)
- [Azure Web Application Firewall on Azure Application Gateway bot protection overview](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/bot-protection-overview)
- [Resource logs for Azure Web Application Firewall](https://learn.microsoft.com/en-us/azure/web-application-firewall/ag/web-application-firewall-logs)
- [Application Gateway pricing](https://azure.microsoft.com/en-us/pricing/details/application-gateway/)
- [Terraform azurerm_web_application_firewall_policy](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/web_application_firewall_policy)
- [Terraform azurerm_application_gateway](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_gateway)
