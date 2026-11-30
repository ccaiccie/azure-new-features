#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Private Endpoint Network Policies.
# Default mode is DRY RUN (EXECUTE=0): commands are printed but NOT executed.
# To run live against your logged-in Azure subscription:
#   EXECUTE=1 RG="ntpepol-rg" VNET="ntpepol-vnet" SUBNET="snet-private-endpoints" ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-ntpepol-rg}"
VNET="${VNET:-ntpepol-vnet}"
SUBNET="${SUBNET:-snet-private-endpoints}"
POLICY_MODE="${POLICY_MODE:-Enabled}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  fi
}

echo "=== Azure Private Endpoint Network Policies CLI Walkthrough ==="
echo "Mode: $( [[ "${EXECUTE}" == "1" ]] && echo "LIVE EXECUTION" || echo "DRY RUN (EXECUTE=0)" )"
echo "Target: RG=${RG}, VNet=${VNET}, Subnet=${SUBNET}"
echo ""

echo "# 1. Verify current privateEndpointNetworkPolicies value on the subnet"
run_cmd az network vnet subnet show \
  --resource-group "${RG}" \
  --vnet-name "${VNET}" \
  --name "${SUBNET}" \
  --query "{subnet:name, policy:privateEndpointNetworkPolicies}" \
  --output table

echo ""
echo "# 2. Enable NSG policies only (NetworkSecurityGroupEnabled)"
run_cmd az network vnet subnet update \
  --resource-group "${RG}" \
  --vnet-name "${VNET}" \
  --name "${SUBNET}" \
  --private-endpoint-network-policies NetworkSecurityGroupEnabled

echo ""
echo "# 3. Enable Route Table (UDR) policies only (RouteTableEnabled)"
run_cmd az network vnet subnet update \
  --resource-group "${RG}" \
  --vnet-name "${VNET}" \
  --name "${SUBNET}" \
  --private-endpoint-network-policies RouteTableEnabled

echo ""
echo "# 4. Enable both NSG and Route Table policies (Enabled) or custom POLICY_MODE"
run_cmd az network vnet subnet update \
  --resource-group "${RG}" \
  --vnet-name "${VNET}" \
  --name "${SUBNET}" \
  --private-endpoint-network-policies "${POLICY_MODE}"

echo ""
echo "# 5. Verify updated policy state"
run_cmd az network vnet subnet show \
  --resource-group "${RG}" \
  --vnet-name "${VNET}" \
  --name "${SUBNET}" \
  --query "{subnet:name, policy:privateEndpointNetworkPolicies}" \
  --output table

echo ""
echo "# 6. Return subnet to default (Disabled)"
run_cmd az network vnet subnet update \
  --resource-group "${RG}" \
  --vnet-name "${VNET}" \
  --name "${SUBNET}" \
  --private-endpoint-network-policies Disabled

echo ""
echo "Done. Set EXECUTE=1 only when you want to modify an existing subnet."
