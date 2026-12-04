#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Azure CLI walkthrough for Azure Firewall Policy DNAT rules.
# EXECUTE defaults to 0 (dry-run mode): commands are printed, not executed.
# Set EXECUTE=1 only in a sandbox subscription after reviewing Azure Firewall
# and Public IP hourly pricing.

EXECUTE="${EXECUTE:-0}"

SUBSCRIPTION_ID="${SUBSCRIPTION_ID:-00000000-0000-0000-0000-000000000000}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-dnat-rules-demo}"
LOCATION="${LOCATION:-eastus}"
POLICY_NAME="${POLICY_NAME:-afwp-dnat-demo}"
RCG_NAME="${RCG_NAME:-DefaultDnatRuleCollectionGroup}"
COLLECTION_NAME="${COLLECTION_NAME:-rc-dnat-web-demo}"
RULE_NAME="${RULE_NAME:-dnat-https-app-demo}"

# RFC 5737 documentation-range placeholders (never use * or 0.0.0.0/0 as source)
SOURCE_CIDR="${SOURCE_CIDR:-198.51.100.10/32}"
FIREWALL_PUBLIC_IP="${FIREWALL_PUBLIC_IP:-203.0.113.10}"
DESTINATION_PORT="${DESTINATION_PORT:-443}"
TRANSLATED_IP="${TRANSLATED_IP:-192.0.2.70}"
TRANSLATED_PORT="${TRANSLATED_PORT:-8443}"

run_cmd() {
  if [ "$EXECUTE" = "1" ]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Firewall Policy DNAT CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Target subscription placeholder: ${SUBSCRIPTION_ID}"
echo ""

# Step 1: Create the Azure Firewall Policy
run_cmd az network firewall policy create \
  --name "${POLICY_NAME}" \
  --resource-group "${RESOURCE_GROUP}" \
  --location "${LOCATION}" \
  --sku Standard

# Step 2: Create the Rule Collection Group (priority 200)
run_cmd az network firewall policy rule-collection-group create \
  --name "${RCG_NAME}" \
  --policy-name "${POLICY_NAME}" \
  --resource-group "${RESOURCE_GROUP}" \
  --priority 200

# Step 3: Add the DNAT Rule Collection with a specific source CIDR (no wildcard)
run_cmd az network firewall policy rule-collection-group collection add-nat-collection \
  --name "${COLLECTION_NAME}" \
  --collection-priority 200 \
  --policy-name "${POLICY_NAME}" \
  --resource-group "${RESOURCE_GROUP}" \
  --rule-collection-group-name "${RCG_NAME}" \
  --action DNAT \
  --rule-name "${RULE_NAME}" \
  --description "Publish private app over HTTPS from trusted source CIDR" \
  --ip-protocols TCP \
  --source-addresses "${SOURCE_CIDR}" \
  --destination-addresses "${FIREWALL_PUBLIC_IP}" \
  --destination-ports "${DESTINATION_PORT}" \
  --translated-address "${TRANSLATED_IP}" \
  --translated-port "${TRANSLATED_PORT}"

echo ""
echo "Dry-run complete. No cloud resources were created."
