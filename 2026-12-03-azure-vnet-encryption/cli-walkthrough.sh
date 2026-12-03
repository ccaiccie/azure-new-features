#!/usr/bin/env bash
set -euo pipefail

# Dry-run by default: EXECUTE=0 prints the official Azure CLI commands without running them.
# Set EXECUTE=1 only when you are signed in to an Azure subscription and want to run them.
EXECUTE="${EXECUTE:-0}"
RG="${RG:-test-rg}"
LOCATION="${LOCATION:-eastus2}"
VNET="${VNET:-vnet-1}"
SUBNET="${SUBNET:-subnet-1}"
VNET_PREFIX="${VNET_PREFIX:-10.0.0.0/16}"
SUBNET_PREFIX="${SUBNET_PREFIX:-10.0.0.0/24}"
ENFORCEMENT="${ENFORCEMENT:-allowUnencrypted}"

run_cmd() {
  echo "+ $*"
  if [ "$EXECUTE" = "1" ]; then
    "$@"
  fi
}

echo "=== Azure Virtual Network Encryption CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "# Prerequisite: Azure CLI 2.31.0 or later (check with: az version)"
echo

echo "# 1. Create resource group"
run_cmd az group create --name "$RG" --location "$LOCATION"

echo
echo "# 2. Create virtual network with encryption enabled"
run_cmd az network vnet create \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --name "$VNET" \
  --enable-encryption true \
  --encryption-enforcement-policy "$ENFORCEMENT" \
  --address-prefixes "$VNET_PREFIX" \
  --subnet-name "$SUBNET" \
  --subnet-prefixes "$SUBNET_PREFIX"

echo
echo "# 3. Optional: enable encryption on an existing virtual network"
run_cmd az network vnet update \
  --resource-group "$RG" \
  --name "$VNET" \
  --enable-encryption true \
  --encryption-enforcement-policy "$ENFORCEMENT"

echo
echo "# 4. Verify encryption configuration on the virtual network"
run_cmd az network vnet show \
  --resource-group "$RG" \
  --name "$VNET" \
  --query encryption \
  --output tsv

echo
echo "# 5. Clean up resource group when finished"
run_cmd az group delete --name "$RG" --yes

if [ "$EXECUTE" = "0" ]; then
  echo
  echo "Dry-run complete. No Azure resources were created. Set EXECUTE=1 to run against your subscription."
fi
