#!/usr/bin/env bash
# Official Azure CLI walkthrough for Application Gateway WAF exclusions and tuning.
# SAFE BY DEFAULT: EXECUTE=0 prints each command without calling Azure.
# Never runs `az login`. To execute against your own test subscription after
# signing in manually and checking pricing, run: EXECUTE=1 bash cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"

RG="${RG:-rg-waf-tuning-lab-001}"
LOCATION="${LOCATION:-eastus}"
POLICY="${POLICY:-wafpol-tuning-lab-001}"
RULE_TYPE="${RULE_TYPE:-Microsoft_DefaultRuleSet}"
RULE_VERSION="${RULE_VERSION:-2.1}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Application Gateway WAF Tuning CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Note: A WAF policy does not inspect traffic until attached to a WAF_v2 Application Gateway (billable per hour)."
echo ""

echo "# 1. Create a WAF policy (starts in Detection mode by default)"
run_cmd az network application-gateway waf-policy create \
  --resource-group "$RG" \
  --name "$POLICY" \
  --location "$LOCATION" \
  --type "$RULE_TYPE" \
  --version "$RULE_VERSION"

echo ""
echo "# 2. Configure policy settings: Detection mode, request body limits, and log scrubbing"
run_cmd az network application-gateway waf-policy policy-setting update \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --mode Detection \
  --state Enabled \
  --request-body-check true \
  --request-body-enforcement true \
  --request-body-inspect-limit-in-kb 128 \
  --max-request-body-size-in-kb 128 \
  --file-upload-enforcement true \
  --file-upload-limit-in-mb 100 \
  --log-scrubbing-state Enabled \
  --scrubbing-rules "[{state:Enabled,match-variable:RequestHeaderNames,selector-match-operator:Equals,selector:Authorization},{state:Enabled,match-variable:RequestJSONArgNames,selector-match-operator:Equals,selector:password},{state:Enabled,match-variable:RequestIPAddress,selector-match-operator:EqualsAny,selector:null}]"

echo ""
echo "# 3. Add a single-rule override (set one noisy SQLI rule to Log instead of disabling the group)"
run_cmd az network application-gateway waf-policy managed-rule rule-set add \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --type "$RULE_TYPE" \
  --version "$RULE_VERSION" \
  --group-name SQLI \
  --rule rule-id=942430 state=Enabled action=Log

echo ""
echo "# 4. Add a narrow per-rule exclusion (recommended over broad global exclusions)"
run_cmd az network application-gateway waf-policy managed-rule exclusion rule-set add \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --match-variable RequestArgValues \
  --match-operator Equals \
  --selector search_filter \
  --type "$RULE_TYPE" \
  --version "$RULE_VERSION" \
  --group-name SQLI \
  --rule-ids 942430

echo ""
echo "# 5. Add a global exclusion for a known authentication token header (narrow exact selector)"
run_cmd az network application-gateway waf-policy managed-rule exclusion add \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --match-variable RequestHeaderValues \
  --selector-match-operator Equals \
  --selector X-Example-Auth-Token

echo ""
echo "# 6. Inspect configured exclusions and policy settings"
run_cmd az network application-gateway waf-policy managed-rule exclusion list \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --output table

run_cmd az network application-gateway waf-policy policy-setting list \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --output table

echo ""
echo "# 7. After reviewing logs in Detection mode and validating exclusions, switch to Prevention"
run_cmd az network application-gateway waf-policy policy-setting update \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --mode Prevention \
  --state Enabled
