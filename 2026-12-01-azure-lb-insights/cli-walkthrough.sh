#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Load Balancer Insights,
# multi-dimensional metrics, diagnostic settings, and VNet flow logs.
#
# SAFETY DEFAULT: EXECUTE=0 prints every command without running it.
# To execute against a dedicated NON-PRODUCTION lab resource group:
#   EXECUTE=1 RG="lbi-lab-rg" LB_NAME="lbi-lab-std-lb" LAW_NAME="lbi-lab-law" ./cli-walkthrough.sh
#
# WARNING: Never point this script at a production Load Balancer.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-lbi-lab-rg}"
LB_NAME="${LB_NAME:-lbi-lab-std-lb}"
LAW_NAME="${LAW_NAME:-lbi-lab-law}"
DIAG_NAME="${DIAG_NAME:-lbi-lab-diag}"
REGION="${REGION:-eastus}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    eval "$@"
  fi
}

echo "=== Azure Load Balancer Insights CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [[ "$EXECUTE" != "1" ]]; then
  echo "[DRY-RUN] No commands will be executed. Set EXECUTE=1 to run against a lab RG."
fi

echo ""
echo "# 1. Inspect the Standard Load Balancer resource ID and SKU"
run_cmd "az network lb show --resource-group '${RG}' --name '${LB_NAME}' --query '{id:id,sku:sku.name,frontends:frontendIPConfigurations[].name}' --output table"

echo ""
echo "# 2. Capture resource IDs for Diagnostic Settings (official Monitor Azure Load Balancer doc)"
run_cmd "LB_ID=\$(az network lb show --resource-group '${RG}' --name '${LB_NAME}' --query id --output tsv)"
run_cmd "WS_ID=\$(az monitor log-analytics workspace show --resource-group '${RG}' --workspace-name '${LAW_NAME}' --query id --output tsv)"

echo ""
echo "# 3. Route AllMetrics and LoadBalancerHealthEvent (ALBHealthEvent) to Log Analytics"
run_cmd "az monitor diagnostic-settings create --name '${DIAG_NAME}' --resource \"\${LB_ID}\" --workspace \"\${WS_ID}\" --metrics '[{\"category\":\"AllMetrics\",\"enabled\":true}]' --logs '[{\"category\":\"LoadBalancerHealthEvent\",\"enabled\":true}]'"

echo ""
echo "# 4. Query Data Path Availability (VipAvailability) and Health Probe Status (DipAvailability)"
run_cmd "az monitor metrics list --resource \"\${LB_ID}\" --metric VipAvailability DipAvailability --interval PT1M --aggregation Average --output table"

echo ""
echo "# 5. Query SNAT Connection Count (Sum) and Used/Allocated SNAT Ports (1-minute grain, Average)"
run_cmd "az monitor metrics list --resource \"\${LB_ID}\" --metric SnatConnectionCount --interval PT1M --aggregation Total --output table"
run_cmd "az monitor metrics list --resource \"\${LB_ID}\" --metric UsedSnatPorts AllocatedSnatPorts --interval PT1M --aggregation Average --output table"

echo ""
echo "# 6. List regional Network Watcher flow logs (for VNet flow log / NTANetAnalytics correlation)"
run_cmd "az network watcher flow-log list --location '${REGION}' --output table"

echo ""
echo "=== Done (EXECUTE=${EXECUTE}) ==="
