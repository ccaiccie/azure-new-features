#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Azure CLI walkthrough for Application Gateway health probes.
# Dry-run by default: EXECUTE=0 prints every command without calling Azure.
# WARNING: Never run against a production Application Gateway or modify production probes.

EXECUTE="${EXECUTE:-0}"
RG="${RG:-appgw-probe-lab-rg}"
APPGW="${APPGW:-appgw-probe-lab-gw}"
PROBE_NAME="${PROBE_NAME:-appgw-probe-lab-custom-probe}"
HTTP_SETTINGS="${HTTP_SETTINGS:-appgw-probe-lab-be-http-settings}"
PROBE_HOST="${PROBE_HOST:-app-health.contoso.example}"
PROBE_PATH="${PROBE_PATH:-/healthz}"
PROBE_PORT="${PROBE_PORT:-8080}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  fi
}

echo "=== Azure Application Gateway Health Probes CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute against isolated lab)"
echo ""

echo "# 1. List existing custom health probes on the lab Application Gateway"
run_cmd az network application-gateway probe list \
  --resource-group "${RG}" \
  --gateway-name "${APPGW}" \
  --output table

echo ""
echo "# 2. Create a custom HTTP health probe (v2 SKU custom port, status code match, min-servers=0)"
run_cmd az network application-gateway probe create \
  --resource-group "${RG}" \
  --gateway-name "${APPGW}" \
  --name "${PROBE_NAME}" \
  --protocol Http \
  --host "${PROBE_HOST}" \
  --path "${PROBE_PATH}" \
  --port "${PROBE_PORT}" \
  --interval 30 \
  --timeout 30 \
  --threshold 3 \
  --min-servers 0 \
  --match-status-codes 200-399

echo ""
echo "# 3. Associate the custom probe with the backend HTTP settings"
run_cmd az network application-gateway http-settings update \
  --resource-group "${RG}" \
  --gateway-name "${APPGW}" \
  --name "${HTTP_SETTINGS}" \
  --probe "${PROBE_NAME}"

echo ""
echo "# 4. Show detailed configuration of the custom probe"
run_cmd az network application-gateway probe show \
  --resource-group "${RG}" \
  --gateway-name "${APPGW}" \
  --name "${PROBE_NAME}" \
  --output json

echo ""
echo "# 5. Inspect live Backend Health report (Healthy, Unhealthy, or Unknown)"
run_cmd az network application-gateway show-backend-health \
  --resource-group "${RG}" \
  --name "${APPGW}" \
  --output json

echo ""
echo "# 6. Optional cleanup: remove custom probe (only after detaching from HTTP settings)"
echo "#    Or destroy the entire lab with: terraform destroy"
run_cmd az network application-gateway probe delete \
  --resource-group "${RG}" \
  --gateway-name "${APPGW}" \
  --name "${PROBE_NAME}"
