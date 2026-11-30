#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Azure CLI walkthrough for Azure Routing Preference.
# EXECUTE=0 (default) prints every command without calling Azure.
# To actually run against your signed-in Azure subscription:
#   EXECUTE=1 ./cli-walkthrough.sh

EXECUTE="${EXECUTE:-0}"
RG_NAME="${RG_NAME:-rg-routing-pref-lab}"
LOCATION="${LOCATION:-eastus}"
PIP_INTERNET="${PIP_INTERNET:-rp-lab-pip-internet}"
PIP_MICROSOFT="${PIP_MICROSOFT:-rp-lab-pip-microsoft}"
PREFIX_INTERNET="${PREFIX_INTERNET:-rp-lab-prefix-internet}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Azure Routing Preference CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [[ "$EXECUTE" != "1" ]]; then
  echo "DRY-RUN MODE: No Azure resources will be created. Set EXECUTE=1 to run."
fi
echo

echo "--- Step 1: Create Resource Group ---"
run_cmd az group create \
  --name "$RG_NAME" \
  --location "$LOCATION" \
  --output table

echo
echo "--- Step 2: Create Standard IPv4 Public IP with Internet Routing Preference ---"
run_cmd az network public-ip create \
  --resource-group "$RG_NAME" \
  --name "$PIP_INTERNET" \
  --location "$LOCATION" \
  --sku Standard \
  --allocation-method Static \
  --version IPv4 \
  --zone 1 2 3 \
  --ip-tags RoutingPreference=Internet \
  --output table

echo
echo "--- Step 3: Create Standard IPv4 Public IP with Default Microsoft Network Routing ---"
run_cmd az network public-ip create \
  --resource-group "$RG_NAME" \
  --name "$PIP_MICROSOFT" \
  --location "$LOCATION" \
  --sku Standard \
  --allocation-method Static \
  --version IPv4 \
  --zone 1 2 3 \
  --output table

echo
echo "--- Step 4 (Optional): Create Standard IPv4 Public IP Prefix (/31) with Internet Routing ---"
run_cmd az network public-ip prefix create \
  --resource-group "$RG_NAME" \
  --name "$PREFIX_INTERNET" \
  --location "$LOCATION" \
  --sku Standard \
  --version IPv4 \
  --length 31 \
  --zone 1 2 3 \
  --ip-tags RoutingPreference=Internet \
  --output table

echo
echo "--- Step 5: Verify Routing Preference IP Tags (omitting subscription/resource IDs) ---"
run_cmd az network public-ip show \
  --resource-group "$RG_NAME" \
  --name "$PIP_INTERNET" \
  --query "{name:name, sku:sku.name, version:publicIPAddressVersion, zones:zones, ipTags:ipTags, ip:ipAddress}" \
  --output json

run_cmd az network public-ip show \
  --resource-group "$RG_NAME" \
  --name "$PIP_MICROSOFT" \
  --query "{name:name, sku:sku.name, version:publicIPAddressVersion, zones:zones, ipTags:ipTags, ip:ipAddress}" \
  --output json

echo
echo "--- Step 6: Clean Up (remove all lab resources) ---"
echo "When finished, delete the resource group to stop all charges:"
echo "  az group delete --name \"$RG_NAME\" --yes --no-wait"
