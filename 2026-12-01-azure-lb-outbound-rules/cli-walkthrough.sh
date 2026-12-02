#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Load Balancer Outbound Rules.
# Dry-run by default: EXECUTE=0 prints commands without running them.
# WARNING: Never run against a production load balancer or production SNAT config.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-lab-alb-outbound-rg}"
LOCATION="${LOCATION:-eastus}"
LB_NAME="${LB_NAME:-lab-alb-outbound-lb}"
PIP_NAME="${PIP_NAME:-lab-alb-outbound-pip}"
FE_NAME="${FE_NAME:-lab-alb-outbound-fe-ip}"
POOL_NAME="${POOL_NAME:-lab-alb-outbound-bepool}"
RULE_NAME="${RULE_NAME:-lab-alb-outbound-rule}"
OUTBOUND_PORTS="${OUTBOUND_PORTS:-1024}"
IDLE_TIMEOUT="${IDLE_TIMEOUT:-4}"
PROTOCOL="${PROTOCOL:-All}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Load Balancer Outbound Rules CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = live execution)"
echo "Target RG: ${RG} | LB: ${LB_NAME} | Rule: ${RULE_NAME}"
echo ""

# 1. Create isolated lab resource group
run_cmd az group create \
  --name "$RG" \
  --location "$LOCATION"

# 2. Create a Standard SKU static Public IP (Basic Public IPs are not supported on Standard LB)
run_cmd az network public-ip create \
  --resource-group "$RG" \
  --name "$PIP_NAME" \
  --sku Standard \
  --allocation-method Static

# 3. Create a Public Standard Load Balancer with a frontend IP and backend pool
run_cmd az network lb create \
  --resource-group "$RG" \
  --name "$LB_NAME" \
  --sku Standard \
  --public-ip-address "$PIP_NAME" \
  --frontend-ip-name "$FE_NAME" \
  --backend-pool-name "$POOL_NAME"

# 4. (Optional) If an inbound load-balancing rule uses this same frontend IP,
# disable automatic outbound SNAT on the inbound rule first:
#   az network lb rule update --resource-group "$RG" --lb-name "$LB_NAME" \
#     --name "<inbound-rule-name>" --disable-outbound-snat true

# 5. Create the explicit outbound rule
# - --outbound-ports must be 0 (default allocation) or a multiple of 8
# - --idle-timeout range is 4 to 120 minutes
# - --protocol accepts All, Tcp, or Udp (ICMP is not supported)
run_cmd az network lb outbound-rule create \
  --resource-group "$RG" \
  --lb-name "$LB_NAME" \
  --name "$RULE_NAME" \
  --frontend-ip-configs "$FE_NAME" \
  --address-pool "$POOL_NAME" \
  --protocol "$PROTOCOL" \
  --outbound-ports "$OUTBOUND_PORTS" \
  --idle-timeout "$IDLE_TIMEOUT" \
  --enable-tcp-reset true

# 6. Inspect the created outbound rule
run_cmd az network lb outbound-rule show \
  --resource-group "$RG" \
  --lb-name "$LB_NAME" \
  --name "$RULE_NAME" \
  --output table

# 7. List all outbound rules on the load balancer
run_cmd az network lb outbound-rule list \
  --resource-group "$RG" \
  --lb-name "$LB_NAME" \
  --output table

# 8. Cleanup command (run when finished to stop billing)
echo ""
echo "# Cleanup (uncomment or run manually when finished):"
echo "# az group delete --name \"$RG\" --yes --no-wait"
