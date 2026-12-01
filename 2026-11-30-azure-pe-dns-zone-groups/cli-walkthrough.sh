#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Private Endpoint DNS Zone Groups.
# Dry-run mode is enabled by default (EXECUTE=0). Set EXECUTE=1 only when you
# intentionally want to run commands against an authenticated Azure subscription.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-pe-dns-zone-group-lab}"
LOCATION="${LOCATION:-eastus2}"
VNET="${VNET:-vnet-pe-dns-lab}"
SUBNET="${SUBNET:-snet-private-endpoints}"
STORAGE="${STORAGE:-stpednslabdemo001}"
ZONE="${ZONE:-privatelink.blob.core.windows.net}"
PE_NAME="${PE_NAME:-pe-blob-dns-lab}"
ZG_NAME="${ZG_NAME:-default}"
ZONE_CONFIG_NAME="${ZONE_CONFIG_NAME:-blob-zone-config}"

run_cmd() {
  echo ""
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN] Skipped because EXECUTE=0. Export EXECUTE=1 to run."
  fi
}

echo "=== Azure Private Endpoint DNS Zone Group CLI Walkthrough ==="
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION (billable resources may be created)" || echo "DRY-RUN (EXECUTE=0, zero changes)" )"

echo ""
echo "--- Step 1: Create Resource Group, VNet, Subnet, and Private DNS Zone ---"
run_cmd az group create --name "$RG" --location "$LOCATION"
run_cmd az network vnet create \
  --resource-group "$RG" \
  --name "$VNET" \
  --address-prefixes 10.42.0.0/16 \
  --subnet-name "$SUBNET" \
  --subnet-prefixes 10.42.1.0/24

run_cmd az network private-dns zone create \
  --resource-group "$RG" \
  --name "$ZONE"

run_cmd az network private-dns link vnet create \
  --resource-group "$RG" \
  --zone-name "$ZONE" \
  --name "link-${VNET}" \
  --virtual-network "$VNET" \
  --registration-enabled false

echo ""
echo "--- Step 2: Create Private DNS Zone Group on an Existing Private Endpoint ---"
run_cmd az network private-endpoint dns-zone-group create \
  --resource-group "$RG" \
  --endpoint-name "$PE_NAME" \
  --name "$ZG_NAME" \
  --private-dns-zone "$ZONE" \
  --zone-name "$ZONE_CONFIG_NAME"

echo ""
echo "--- Step 3: Verify Zone Group and Automatically Created A Record ---"
run_cmd az network private-endpoint dns-zone-group list \
  --resource-group "$RG" \
  --endpoint-name "$PE_NAME" \
  --output table

run_cmd az network private-endpoint dns-zone-group show \
  --resource-group "$RG" \
  --endpoint-name "$PE_NAME" \
  --name "$ZG_NAME" \
  --output json

run_cmd az network private-dns record-set a list \
  --resource-group "$RG" \
  --zone-name "$ZONE" \
  --output table

echo ""
echo "--- Step 4: Remove a Zone Entry or Delete the Entire Zone Group ---"
run_cmd az network private-endpoint dns-zone-group remove \
  --resource-group "$RG" \
  --endpoint-name "$PE_NAME" \
  --name "$ZG_NAME" \
  --zone-name "$ZONE_CONFIG_NAME"

run_cmd az network private-endpoint dns-zone-group delete \
  --resource-group "$RG" \
  --endpoint-name "$PE_NAME" \
  --name "$ZG_NAME"

echo ""
echo "--- Step 5: Full Cleanup (deletes the lab resource group) ---"
run_cmd az group delete --name "$RG" --yes --no-wait
