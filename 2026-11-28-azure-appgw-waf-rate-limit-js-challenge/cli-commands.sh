#!/usr/bin/env bash
# Verified Azure CLI commands for Application Gateway WAF_v2 rate-limit custom rules
# and cleanup checks. Run these interactively in your own lab subscription.
#
# COST WARNING: Application Gateway WAF_v2 bills per gateway-hour and per capacity
# unit-hour (partial hours are billed as full hours) until the gateway is deleted.

RG="rg-appgw-waf-lab"
POLICY="wafdemo-waf-policy"

# 1. Inspect the WAF policy created by Terraform
az network application-gateway waf-policy show \
  --resource-group "$RG" \
  --name "$POLICY" \
  --output table

# 2. List custom rules on the WAF policy
az network application-gateway waf-policy custom-rule list \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --output table

# 3. Example: Create a Rate Limit custom rule via Azure CLI (matches official Microsoft Learn syntax)
# az network application-gateway waf-policy custom-rule create \
#   --policy-name "$POLICY" \
#   --resource-group "$RG" \
#   --name ClientIPRateLimitRule \
#   --priority 30 \
#   --rule-type RateLimitRule \
#   --action Block \
#   --rate-limit-duration OneMin \
#   --rate-limit-threshold 100 \
#   --group-by-user-session '[{"groupByVariables":[{"variableName":"ClientAddr"}]}]'
#
# az network application-gateway waf-policy custom-rule match-condition add \
#   --policy-name "$POLICY" \
#   --resource-group "$RG" \
#   --name ClientIPRateLimitRule \
#   --match-variables RequestUri \
#   --operator BeginsWith \
#   --values /login

# 4. Verify no Application Gateway remains after terraform destroy
az network application-gateway list \
  --resource-group "$RG" \
  --output table

# 5. Optional fallback cleanup if you want to remove the entire resource group via CLI
# az group delete --name "$RG" --yes --no-wait
