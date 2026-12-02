#!/usr/bin/env bash
# Azure Traffic Manager CLI Walkthrough — SAFE BY DEFAULT (dry-run only).
# No Azure resources are created unless you explicitly run: EXECUTE=1 bash ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"

RG_NAME="${RG_NAME:-rg-tm-lab-demo}"
RG_LOCATION="${RG_LOCATION:-eastus}"
PROFILE_NAME="${PROFILE_NAME:-tm-profile-lab-demo}"
DNS_NAME="${DNS_NAME:-tm-lab-demo-unique-001}"
ROUTING_METHOD="${ROUTING_METHOD:-Priority}"
PRIMARY_TARGET="${PRIMARY_TARGET:-app-primary.example.com}"
SECONDARY_TARGET="${SECONDARY_TARGET:-app-secondary.example.com}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Traffic Manager CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute against active az subscription)"
echo "WARNING: Setting EXECUTE=1 creates billable Azure Traffic Manager resources."
echo ""

echo "# 1. Create resource group"
run_cmd az group create \
  --name "$RG_NAME" \
  --location "$RG_LOCATION"

echo ""
echo "# 2. Create Traffic Manager profile (Priority routing, HTTPS monitor, TTL 60s)"
run_cmd az network traffic-manager profile create \
  --name "$PROFILE_NAME" \
  --resource-group "$RG_NAME" \
  --routing-method "$ROUTING_METHOD" \
  --unique-dns-name "$DNS_NAME" \
  --ttl 60 \
  --protocol HTTPS \
  --port 443 \
  --path "/health" \
  --interval 30 \
  --timeout 10 \
  --max-failures 3

echo ""
echo "# 3. Add primary and failover external endpoints"
run_cmd az network traffic-manager endpoint create \
  --name "ep-primary-external" \
  --profile-name "$PROFILE_NAME" \
  --resource-group "$RG_NAME" \
  --type externalEndpoints \
  --target "$PRIMARY_TARGET" \
  --priority 1 \
  --endpoint-status Enabled

run_cmd az network traffic-manager endpoint create \
  --name "ep-secondary-external" \
  --profile-name "$PROFILE_NAME" \
  --resource-group "$RG_NAME" \
  --type externalEndpoints \
  --target "$SECONDARY_TARGET" \
  --priority 2 \
  --endpoint-status Enabled

echo ""
echo "# 4. Inspect profile status and endpoint monitor states"
run_cmd az network traffic-manager profile show \
  --name "$PROFILE_NAME" \
  --resource-group "$RG_NAME" \
  --output table

echo ""
echo "# 5. Verify DNS resolution (direct client-to-endpoint flow)"
run_cmd nslookup "${DNS_NAME}.trafficmanager.net"

echo ""
echo "# 6. Cleanup (delete resource group to stop all billing)"
echo "# Run manually when finished:"
echo "az group delete --name ${RG_NAME} --yes --no-wait"
