#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Azure CLI walkthrough for Private DNS Virtual Network Links.
# Dry-run mode is the default (EXECUTE=0): commands are printed without modifying Azure.
# To execute against your active Azure CLI subscription, run:
#   EXECUTE=1 bash cli-walkthrough.sh

EXECUTE="${EXECUTE:-0}"
LOCATION="${LOCATION:-eastus2}"
RG="${RG:-rg-pdns-vnet-links-lab}"
ZONE="${ZONE:-corp.internal.example}"
VNET_REG="${VNET_REG:-vnet-pdns-reg-lab}"
VNET_RES="${VNET_RES:-vnet-pdns-res-lab}"
LINK_REG="${LINK_REG:-link-registration-vnet}"
LINK_RES="${LINK_RES:-link-resolution-vnet}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  fi
}

echo "=== Azure Private DNS VNet Links CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Safe default: EXECUTE=0 prints commands only. Set EXECUTE=1 to run."
echo ""

echo "# 1. Create resource group and two RFC 1918 virtual networks (no VMs, no public IPs)"
run_cmd az group create --name "${RG}" --location "${LOCATION}"
run_cmd az network vnet create --resource-group "${RG}" --name "${VNET_REG}" --address-prefix "10.40.0.0/16" --location "${LOCATION}"
run_cmd az network vnet create --resource-group "${RG}" --name "${VNET_RES}" --address-prefix "10.41.0.0/16" --location "${LOCATION}"

echo ""
echo "# 2. Create the Azure Private DNS zone"
run_cmd az network private-dns zone create --resource-group "${RG}" --name "${ZONE}"

echo ""
echo "# 3. Create a registration virtual network link (auto-registration enabled)"
run_cmd az network private-dns link vnet create \
  --resource-group "${RG}" \
  --zone-name "${ZONE}" \
  --name "${LINK_REG}" \
  --virtual-network "${VNET_REG}" \
  --registration-enabled true

echo ""
echo "# 4. Create a resolution-only virtual network link (auto-registration disabled)"
run_cmd az network private-dns link vnet create \
  --resource-group "${RG}" \
  --zone-name "${ZONE}" \
  --name "${LINK_RES}" \
  --virtual-network "${VNET_RES}" \
  --registration-enabled false \
  --resolution-policy Default

echo ""
echo "# 5. Verify both virtual network links and list zone links"
run_cmd az network private-dns link vnet list --resource-group "${RG}" --zone-name "${ZONE}" --output table
run_cmd az network private-dns link vnet show --resource-group "${RG}" --zone-name "${ZONE}" --name "${LINK_REG}" --output table

echo ""
echo "# 6. Toggle auto-registration off on the registration link (update example)"
run_cmd az network private-dns link vnet update \
  --resource-group "${RG}" \
  --zone-name "${ZONE}" \
  --name "${LINK_REG}" \
  --registration-enabled false

echo ""
echo "# 7. Clean up links and resource group when finished"
run_cmd az network private-dns link vnet delete --resource-group "${RG}" --zone-name "${ZONE}" --name "${LINK_REG}" --yes
run_cmd az network private-dns link vnet delete --resource-group "${RG}" --zone-name "${ZONE}" --name "${LINK_RES}" --yes
run_cmd az group delete --name "${RG}" --yes --no-wait
