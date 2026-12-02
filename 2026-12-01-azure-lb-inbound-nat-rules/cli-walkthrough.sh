#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Load Balancer Inbound NAT Rules.
# Dry-run by default: EXECUTE=0 prints commands without modifying any Azure resource.
# WARNING: Never run against a production load balancer or expose a production VM.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-lb-inbound-nat-lab}"
LB_NAME="${LB_NAME:-lb-inbound-nat-lab}"
FRONTEND_NAME="${FRONTEND_NAME:-lb-frontend}"
BACKEND_POOL_NAME="${BACKEND_POOL_NAME:-lb-backend-pool}"
NIC_NAME="${NIC_NAME:-nic-lb-vm1}"
IP_CONFIG_NAME="${IP_CONFIG_NAME:-ipconfig1}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "[EXECUTE] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "========================================================================"
echo "Azure Load Balancer Inbound NAT Rules - CLI Walkthrough"
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION (EXECUTE=1)" || echo "DRY-RUN (EXECUTE=0, no changes)" )"
echo "========================================================================"
echo ""

echo "Step 1: Create Inbound NAT Rule V1 (1:1 single VM port forwarding: 500 -> 443)"
run_cmd az network lb inbound-nat-rule create \
  --resource-group "$RESOURCE_GROUP" \
  --lb-name "$LB_NAME" \
  --name "myInboundNATruleV1" \
  --protocol Tcp \
  --frontend-ip-name "$FRONTEND_NAME" \
  --frontend-port 500 \
  --backend-port 443

echo ""
echo "Step 2: Attach the V1 Inbound NAT rule to a specific VM NIC IP configuration"
run_cmd az network nic ip-config inbound-nat-rule add \
  --resource-group "$RESOURCE_GROUP" \
  --nic-name "$NIC_NAME" \
  --ip-config-name "$IP_CONFIG_NAME" \
  --lb-name "$LB_NAME" \
  --inbound-nat-rule "myInboundNATruleV1"

echo ""
echo "Step 3: Create Inbound NAT Rule V2 (backend-pool port range: 600-1100 -> 443)"
run_cmd az network lb inbound-nat-rule create \
  --resource-group "$RESOURCE_GROUP" \
  --lb-name "$LB_NAME" \
  --name "myInboundNATruleV2" \
  --protocol Tcp \
  --frontend-ip-name "$FRONTEND_NAME" \
  --backend-pool-name "$BACKEND_POOL_NAME" \
  --frontend-port-range-start 600 \
  --frontend-port-range-end 1100 \
  --backend-port 443

echo ""
echo "Step 4: Expand V2 frontend port allocation to accommodate more backend VMs"
run_cmd az network lb inbound-nat-rule update \
  --resource-group "$RESOURCE_GROUP" \
  --lb-name "$LB_NAME" \
  --name "myInboundNATruleV2" \
  --frontend-port-range-end 1600

echo ""
echo "Step 5: Inspect configured inbound NAT rules"
run_cmd az network lb inbound-nat-rule list \
  --resource-group "$RESOURCE_GROUP" \
  --lb-name "$LB_NAME" \
  --output table

echo ""
echo "Step 6: Clean up inbound NAT rules when finished"
run_cmd az network lb inbound-nat-rule delete \
  --resource-group "$RESOURCE_GROUP" \
  --lb-name "$LB_NAME" \
  --name "myInboundNATruleV2"

run_cmd az network lb inbound-nat-rule delete \
  --resource-group "$RESOURCE_GROUP" \
  --lb-name "$LB_NAME" \
  --name "myInboundNATruleV1"

echo ""
echo "Done. Set EXECUTE=1 only in an isolated sandbox subscription after reviewing every parameter."
