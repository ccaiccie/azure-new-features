#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Firewall Basic.
# Dry-run by default: EXECUTE=0 prints commands without creating billable resources.
# To actually execute against your signed-in Azure subscription, run:
#   EXECUTE=1 bash cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-azfw-basic-lab}"
LOCATION="${LOCATION:-eastus}"
VNET="${VNET:-vnet-azfw-basic-lab}"
FW_NAME="${FW_NAME:-afw-basic-lab}"
POLICY_NAME="${POLICY_NAME:-afwp-basic-lab}"
DATA_PIP="${DATA_PIP:-afw-basic-lab-pip}"
MGMT_PIP="${MGMT_PIP:-afw-basic-lab-mgmt-pip}"
RT_NAME="${RT_NAME:-rt-workload-to-azfw}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "==================================================================="
echo " Azure Firewall Basic - Safe-by-Default Azure CLI Walkthrough"
echo " Mode: $( [[ "$EXECUTE" == "1" ]] && echo 'LIVE EXECUTION (BILLABLE RESOURCES WILL BE CREATED)' || echo 'DRY-RUN (EXECUTE=0, ZERO RESOURCES CREATED)' )"
echo "==================================================================="

# 1. Create resource group and virtual network with required subnets
run_cmd az group create --name "$RG" --location "$LOCATION"

run_cmd az network vnet create \
  --resource-group "$RG" \
  --name "$VNET" \
  --location "$LOCATION" \
  --address-prefixes 10.0.0.0/16 \
  --subnet-name AzureFirewallSubnet \
  --subnet-prefixes 10.0.0.0/26

run_cmd az network vnet subnet create \
  --resource-group "$RG" \
  --vnet-name "$VNET" \
  --name AzureFirewallManagementSubnet \
  --address-prefixes 10.0.1.0/26

run_cmd az network vnet subnet create \
  --resource-group "$RG" \
  --vnet-name "$VNET" \
  --name Workload-SN \
  --address-prefixes 10.0.2.0/24

# 2. Create Standard SKU Static Public IPs (Data + Mandatory Management)
run_cmd az network public-ip create \
  --resource-group "$RG" \
  --name "$DATA_PIP" \
  --location "$LOCATION" \
  --allocation-method Static \
  --sku Standard

run_cmd az network public-ip create \
  --resource-group "$RG" \
  --name "$MGMT_PIP" \
  --location "$LOCATION" \
  --allocation-method Static \
  --sku Standard

# 3. Create Basic Firewall Policy (Alert-only Threat Intel per official docs)
run_cmd az network firewall policy create \
  --resource-group "$RG" \
  --name "$POLICY_NAME" \
  --location "$LOCATION" \
  --sku Basic \
  --threat-intel-mode Alert

# 4. Create Azure Firewall Basic with mandatory management IP configuration
run_cmd az network firewall create \
  --resource-group "$RG" \
  --name "$FW_NAME" \
  --location "$LOCATION" \
  --sku AZFW_VNet \
  --tier Basic \
  --vnet-name "$VNET" \
  --conf-name fw-ip-config \
  --public-ip "$DATA_PIP" \
  --m-conf-name fw-mgmt-ip-config \
  --m-public-ip "$MGMT_PIP" \
  --firewall-policy "$POLICY_NAME"

# 5. Inspect deployed firewall, management IP config, and policy
run_cmd az network firewall show \
  --resource-group "$RG" \
  --name "$FW_NAME" \
  --query "{name:name, sku:sku, threatIntel:threatIntelMode, privateIp:ipConfigurations[0].privateIPAddress}" \
  --output table

run_cmd az network firewall management-ip-config show \
  --resource-group "$RG" \
  --firewall-name "$FW_NAME" \
  --output table

run_cmd az network firewall policy show \
  --resource-group "$RG" \
  --name "$POLICY_NAME" \
  --query "{name:name, sku:sku.tier, threatIntel:threatIntelMode}" \
  --output table

# 6. Cleanup reminder (avoid ongoing hourly firewall charges)
echo ""
echo "Cleanup command (when done testing):"
echo "  az group delete --name $RG --yes --no-wait"
