#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Firewall Web Categories.
# DRY-RUN by default (EXECUTE=0): prints commands without modifying Azure.
# To actually execute against your own logged-in subscription:
#   EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
LOCATION="${LOCATION:-eastus}"
RG_NAME="${RG_NAME:-rg-azfw-webcat-lab}"
POLICY_NAME="${POLICY_NAME:-afwp-webcat-premium-lab}"
RCG_NAME="${RCG_NAME:-rcg-webcat-exceptions-lab}"
SOURCE_CIDR="${SOURCE_CIDR:-192.0.2.0/24}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Firewall Web Categories CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute)"
echo "Note: This script only demonstrates policy and rule-collection-group commands."
echo "      It does NOT deploy a billable Azure Firewall instance."
echo ""

# 1. Create resource group
run_cmd az group create \
  --name "$RG_NAME" \
  --location "$LOCATION"

# 2. Create Azure Firewall Premium policy (SKU must match Firewall SKU)
run_cmd az network firewall policy create \
  --name "$POLICY_NAME" \
  --resource-group "$RG_NAME" \
  --location "$LOCATION" \
  --sku Premium

# 3. Create a Rule Collection Group at priority 300
run_cmd az network firewall policy rule-collection-group create \
  --name "$RCG_NAME" \
  --policy-name "$POLICY_NAME" \
  --resource-group "$RG_NAME" \
  --priority 300

# 4. Priority 100 (processed first): Allow www.linkedin.com exception
run_cmd az network firewall policy rule-collection-group collection add-filter-collection \
  --name "app-allow-linkedin-exception" \
  --policy-name "$POLICY_NAME" \
  --resource-group "$RG_NAME" \
  --rule-collection-group-name "$RCG_NAME" \
  --collection-priority 100 \
  --action Allow \
  --rule-name "allow-linkedin-fqdn" \
  --rule-type ApplicationRule \
  --source-addresses "$SOURCE_CIDR" \
  --protocols Http=80 Https=443 \
  --target-fqdns "www.linkedin.com"

# 5. Priority 200 (processed after 100): Deny SocialNetworking category
run_cmd az network firewall policy rule-collection-group collection add-filter-collection \
  --name "app-deny-social-networking" \
  --policy-name "$POLICY_NAME" \
  --resource-group "$RG_NAME" \
  --rule-collection-group-name "$RCG_NAME" \
  --collection-priority 200 \
  --action Deny \
  --rule-name "deny-social-networking-category" \
  --rule-type ApplicationRule \
  --source-addresses "$SOURCE_CIDR" \
  --protocols Http=80 Https=443 \
  --web-categories SocialNetworking

# 6. Inspect the resulting Rule Collection Group
run_cmd az network firewall policy rule-collection-group show \
  --name "$RCG_NAME" \
  --policy-name "$POLICY_NAME" \
  --resource-group "$RG_NAME" \
  --output jsonc

echo ""
echo "=== Cleanup command (run when finished) ==="
echo "az group delete --name \"$RG_NAME\" --yes --no-wait"
