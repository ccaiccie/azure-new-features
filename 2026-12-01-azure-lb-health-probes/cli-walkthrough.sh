#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Load Balancer Health Probes.
# Dry-run by default (EXECUTE=0): prints commands without modifying any Azure resource.
# WARNING: Never run with EXECUTE=1 against a production Load Balancer or production probes.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-azlb-probes-lab}"
LB="${LB:-lb-azlb-probes-lab}"
LOCATION="${LOCATION:-eastus2}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Load Balancer Health Probes CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Target sandbox: RG=${RG}, LB=${LB}, LOCATION=${LOCATION}"
echo "Note: Set EXECUTE=1 only against a dedicated non-production sandbox."
echo

echo "--- 1. Create a TCP health probe on port 80 (interval 15s, threshold 2) ---"
run_cmd az network lb probe create \
  --resource-group "$RG" \
  --lb-name "$LB" \
  --name probe-tcp-80 \
  --protocol Tcp \
  --port 80 \
  --interval 15 \
  --threshold 2

echo
echo "--- 2. Create an HTTP health probe on port 80 with relative path /healthz ---"
run_cmd az network lb probe create \
  --resource-group "$RG" \
  --lb-name "$LB" \
  --name probe-http-80 \
  --protocol Http \
  --port 80 \
  --path /healthz \
  --interval 15 \
  --threshold 2

echo
echo "--- 3. Create an HTTPS health probe on port 443 (Standard SKU only) ---"
run_cmd az network lb probe create \
  --resource-group "$RG" \
  --lb-name "$LB" \
  --name probe-https-443 \
  --protocol Https \
  --port 443 \
  --path /healthz \
  --interval 15 \
  --threshold 2

echo
echo "--- 4. List and inspect configured health probes ---"
run_cmd az network lb probe list \
  --resource-group "$RG" \
  --lb-name "$LB" \
  --output table

run_cmd az network lb probe show \
  --resource-group "$RG" \
  --lb-name "$LB" \
  --name probe-http-80 \
  --output json

echo
echo "--- 5. Update an existing HTTP probe interval to 10 seconds ---"
run_cmd az network lb probe update \
  --resource-group "$RG" \
  --lb-name "$LB" \
  --name probe-http-80 \
  --interval 10

echo
echo "--- 6. Optional: locate existing Network Watcher flow logs in the region ---"
run_cmd az network watcher flow-log list \
  --location "$LOCATION" \
  --output table

echo
echo "--- 7. Cleanup: delete sandbox probes when finished (remove from any rule first) ---"
run_cmd az network lb probe delete --resource-group "$RG" --lb-name "$LB" --name probe-https-443
run_cmd az network lb probe delete --resource-group "$RG" --lb-name "$LB" --name probe-http-80
run_cmd az network lb probe delete --resource-group "$RG" --lb-name "$LB" --name probe-tcp-80

echo
echo "=== Done (EXECUTE=${EXECUTE}). No changes were made unless EXECUTE=1. ==="
