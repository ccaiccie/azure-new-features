#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Public IP Prefixes.
# Default mode is DRY RUN (EXECUTE=0): commands are printed but NOT executed.
# To execute against your signed-in Azure subscription (billable), run:
#   EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-pip-prefix-lab}"
LOCATION="${LOCATION:-westus2}"
PREFIX_NAME="${PREFIX_NAME:-pip-prefix-lab}"
PREFIX_LENGTH="${PREFIX_LENGTH:-30}"   # Official IPv4 sizes: 28, 29, 30, 31
IP_VERSION="${IP_VERSION:-IPv4}"
PIP_NAME="${PIP_NAME:-pip-from-prefix-01}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Azure Public IP Prefix CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [[ "$EXECUTE" != "1" ]]; then
  echo "[DRY RUN] No Azure resources will be created. Set EXECUTE=1 to run for real."
fi

echo ""
echo "Step 1: Create Resource Group"
run_cmd az group create \
  --name "$RG" \
  --location "$LOCATION"

echo ""
echo "Step 2: Create a Zone-Redundant Standard SKU Public IP Prefix"
run_cmd az network public-ip prefix create \
  --resource-group "$RG" \
  --name "$PREFIX_NAME" \
  --location "$LOCATION" \
  --length "$PREFIX_LENGTH" \
  --sku standard \
  --version "$IP_VERSION" \
  --zone 1 2 3

echo ""
echo "Step 3: Inspect the assigned CIDR block (avoid printing full subscription IDs)"
run_cmd az network public-ip prefix show \
  --resource-group "$RG" \
  --name "$PREFIX_NAME" \
  --query "{name:name, cidr:ipPrefix, length:prefixLength, sku:sku.name, zones:zones}" \
  --output table

echo ""
echo "Step 4: Derive a Static Standard SKU Public IP from the prefix"
run_cmd az network public-ip create \
  --resource-group "$RG" \
  --name "$PIP_NAME" \
  --allocation-method Static \
  --public-ip-prefix "$PREFIX_NAME" \
  --sku Standard \
  --version "$IP_VERSION"

echo ""
echo "Step 5: Verify the derived IP falls inside the prefix CIDR"
run_cmd az network public-ip show \
  --resource-group "$RG" \
  --name "$PIP_NAME" \
  --query "{name:name, ipAddress:ipAddress, allocation:publicIPAllocationMethod, sku:sku.name}" \
  --output table

echo ""
echo "Step 6: Teardown order (delete derived public IPs BEFORE deleting the prefix)"
echo "# Run these when finished to stop billing:"
echo "  az network public-ip delete --resource-group \"$RG\" --name \"$PIP_NAME\""
echo "  az network public-ip prefix delete --resource-group \"$RG\" --name \"$PREFIX_NAME\""
echo "  az group delete --name \"$RG\" --yes --no-wait"
