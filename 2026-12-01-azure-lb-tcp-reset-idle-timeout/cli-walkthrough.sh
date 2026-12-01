#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Azure CLI walkthrough for Azure Load Balancer TCP Reset and Idle Timeout.
# Dry-run by default: EXECUTE=0 prints every command without modifying Azure resources.
# WARNING: Do NOT run EXECUTE=1 against a production load balancer or production backends.

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-lab-alb-tcpreset-demo}"
LB_NAME="${LB_NAME:-lab-alb-tcprst-lb}"
RULE_NAME="${RULE_NAME:-rule-tcp-80-reset}"
NAT_RULE_NAME="${NAT_RULE_NAME:-nat-tcp-2222-reset}"
OUTBOUND_RULE_NAME="${OUTBOUND_RULE_NAME:-outbound-tcp-reset}"
LB_IDLE_TIMEOUT="${LB_IDLE_TIMEOUT:-15}"
NAT_IDLE_TIMEOUT="${NAT_IDLE_TIMEOUT:-10}"
OUTBOUND_IDLE_TIMEOUT="${OUTBOUND_IDLE_TIMEOUT:-20}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN EXECUTE=0] $*"
  fi
}

echo "=== Azure Load Balancer TCP Reset and Idle Timeout CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run only, 1 = execute against isolated lab)"
echo "Target RG: ${RG} | LB: ${LB_NAME}"
echo ""

echo "1. Check Azure CLI version and active subscription context:"
run_cmd az --version
run_cmd az account show --query "{name:name, state:state}" -o table

echo ""
echo "2. Inspect current Load Balancing rule idle timeout and TCP reset setting:"
run_cmd az network lb rule show \
  --resource-group "${RG}" \
  --lb-name "${LB_NAME}" \
  --name "${RULE_NAME}" \
  --query "{name:name, protocol:protocol, idleTimeoutInMinutes:idleTimeoutInMinutes, enableTcpReset:enableTcpReset}" \
  -o table

echo ""
echo "3. Update Load Balancing rule (Standard LB range: 4-100 minutes) and enable TCP reset:"
run_cmd az network lb rule update \
  --resource-group "${RG}" \
  --lb-name "${LB_NAME}" \
  --name "${RULE_NAME}" \
  --idle-timeout "${LB_IDLE_TIMEOUT}" \
  --enable-tcp-reset true

echo ""
echo "4. Confirm saved Load Balancing rule values:"
run_cmd az network lb rule show \
  --resource-group "${RG}" \
  --lb-name "${LB_NAME}" \
  --name "${RULE_NAME}" \
  --query "{name:name, idleTimeoutInMinutes:idleTimeoutInMinutes, enableTcpReset:enableTcpReset}" \
  -o table

echo ""
echo "5. Inspect and update Inbound NAT rule (Standard LB range: 4-100 minutes):"
run_cmd az network lb inbound-nat-rule update \
  --resource-group "${RG}" \
  --lb-name "${LB_NAME}" \
  --name "${NAT_RULE_NAME}" \
  --idle-timeout "${NAT_IDLE_TIMEOUT}" \
  --enable-tcp-reset true

echo ""
echo "6. Inspect and update Outbound rule (Standard LB range: 4-120 minutes):"
run_cmd az network lb outbound-rule update \
  --resource-group "${RG}" \
  --lb-name "${LB_NAME}" \
  --name "${OUTBOUND_RULE_NAME}" \
  --idle-timeout "${OUTBOUND_IDLE_TIMEOUT}" \
  --enable-tcp-reset true

echo ""
echo "7. Check frontend Public IP idle timeout (remember: frontend IP takes precedence for inbound rules):"
run_cmd az network public-ip list \
  --resource-group "${RG}" \
  --query "[].{name:name, sku:sku.name, idleTimeoutInMinutes:idleTimeoutInMinutes}" \
  -o table

echo ""
echo "Done. Re-run with EXECUTE=1 only against an isolated non-production lab."
