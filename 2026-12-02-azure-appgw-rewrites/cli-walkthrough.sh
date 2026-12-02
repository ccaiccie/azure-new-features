#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Application Gateway HTTP header and URL rewrites.
# Dry-run by default: prints commands without modifying Azure unless EXECUTE=1 is explicitly set.
# WARNING: Never run against a production Application Gateway or modify production rewrite rules.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-appgw-rw-lab-rg}"
GW="${GW:-appgw-rw-lab-agw}"
RULE_SET="${RULE_SET:-appgw-rw-lab-rewrite-set}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  fi
}

echo "=== Azure Application Gateway Rewrites CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute against isolated lab)"
echo "Target RG=${RG}, Gateway=${GW}, RuleSet=${RULE_SET}"
echo ""

echo "# 1. List available request headers, response headers, and server variables"
run_cmd az network application-gateway rewrite-rule list-request-headers --output table
run_cmd az network application-gateway rewrite-rule list-response-headers --output table
run_cmd az network application-gateway rewrite-rule condition list-server-variables --output table

echo ""
echo "# 2. Create a rewrite rule set on an isolated lab v2 Application Gateway"
run_cmd az network application-gateway rewrite-rule set create \
  --resource-group "${RG}" \
  --gateway-name "${GW}" \
  --name "${RULE_SET}"

echo ""
echo "# 3. Create Rule 1 (sequence 100): add HSTS response header and strip X-Forwarded-For port"
run_cmd az network application-gateway rewrite-rule create \
  --resource-group "${RG}" \
  --gateway-name "${GW}" \
  --rule-set-name "${RULE_SET}" \
  --name "add-security-and-xff" \
  --sequence 100 \
  --request-headers "X-Forwarded-For={var_add_x_forwarded_for_proxy}" \
  --response-headers "Strict-Transport-Security=max-age=31536000; includeSubDomains"

echo ""
echo "# 4. Create Rule 2 (sequence 120): URL path and query-string rewrite"
run_cmd az network application-gateway rewrite-rule create \
  --resource-group "${RG}" \
  --gateway-name "${GW}" \
  --rule-set-name "${RULE_SET}" \
  --name "rewrite-article-url" \
  --sequence 120 \
  --modified-path "/article.aspx" \
  --modified-query-string "id={var_uri_path_1}&title={var_uri_path_2}" \
  --enable-reroute false

echo ""
echo "# 5. Add a condition on server variable var_uri_path with regex capture groups"
run_cmd az network application-gateway rewrite-rule condition create \
  --resource-group "${RG}" \
  --gateway-name "${GW}" \
  --rule-set-name "${RULE_SET}" \
  --rule-name "rewrite-article-url" \
  --variable "var_uri_path" \
  --pattern ".*article/(.*)/(.*)" \
  --ignore-case true \
  --negate false

echo ""
echo "# 6. Inspect the rewrite rule set and rules"
run_cmd az network application-gateway rewrite-rule set show \
  --resource-group "${RG}" \
  --gateway-name "${GW}" \
  --name "${RULE_SET}"

echo ""
echo "# 7. Cleanup (optional): delete the rewrite rule set after detaching from any routing rule"
echo "# az network application-gateway rewrite-rule set delete --resource-group \"${RG}\" --gateway-name \"${GW}\" --name \"${RULE_SET}\""
