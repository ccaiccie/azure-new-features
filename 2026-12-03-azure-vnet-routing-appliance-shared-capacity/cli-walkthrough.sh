#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Virtual Network Routing Appliance
# Shared Capacity (Public Preview).
#
# DRY-RUN BY DEFAULT: EXECUTE=0 prints the exact official commands without
# creating or modifying any Azure resources.
#
# To run live against your active Azure CLI subscription (ONLY after confirming
# cost, Preview feature registration, region eligibility, and quota):
#   EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-test-rg}"
LOCATION="${LOCATION:-eastus}"
PROVIDER_VNET="${PROVIDER_VNET:-provider-vnet}"
CONSUMER_VNET="${CONSUMER_VNET:-consumer-vnet}"
PROVIDER_VNA="${PROVIDER_VNA:-provider-vna}"
CONSUMER_VNA="${CONSUMER_VNA:-consumer-vna}"

run_cmd() {
  echo ""
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    eval "$@"
  fi
}

echo "========================================================================"
echo "Azure VNet Routing Appliance Shared Capacity (Public Preview) Walkthrough"
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo 'LIVE EXECUTION (billable!)' || echo 'DRY-RUN (EXECUTE=0, zero resources created)' )"
echo "========================================================================"
echo "WARNING: A 200-Gbps routing appliance can be costly, and shared capacity"
echo "is Public Preview. Confirm feature registration, region eligibility, and"
echo "quota (default 2 appliances per subscription per region) before running."

echo ""
echo "# 1. Check Preview feature registration and Microsoft.Network provider"
run_cmd "az feature show --namespace Microsoft.Network --name AllowVirtualNetworkApplianceCapacityProvider --query properties.state -o tsv"
run_cmd "az provider show --namespace Microsoft.Network --query registrationState -o tsv"

echo ""
echo "# 2. Retrieve existing VirtualNetworkApplianceSubnet IDs (same region)"
run_cmd "providerSubnetId=\$(az network vnet subnet show --resource-group \"$RG\" --vnet-name \"$PROVIDER_VNET\" --name VirtualNetworkApplianceSubnet --query id --output tsv)"
run_cmd "consumerSubnetId=\$(az network vnet subnet show --resource-group \"$RG\" --vnet-name \"$CONSUMER_VNET\" --name VirtualNetworkApplianceSubnet --query id --output tsv)"

echo ""
echo "# 3. Create the 200-Gbps capacity provider (only 200 Gbps is supported)"
run_cmd "az network virtual-network-appliance create --name \"$PROVIDER_VNA\" --resource-group \"$RG\" --location \"$LOCATION\" --subnet \"id=\$providerSubnetId\" --bandwidth-in-gbps 200"

echo ""
echo "# 4. Verify provider provisioning succeeded and capture its full resource ID"
run_cmd "az network virtual-network-appliance show --name \"$PROVIDER_VNA\" --resource-group \"$RG\" --output json"
run_cmd "providerId=\$(az network virtual-network-appliance show --name \"$PROVIDER_VNA\" --resource-group \"$RG\" --query id --output tsv)"

echo ""
echo "# 5. Create the consumer (bandwidth 0 selects shared capacity; pass id= object)"
run_cmd "az network virtual-network-appliance create --name \"$CONSUMER_VNA\" --resource-group \"$RG\" --location \"$LOCATION\" --subnet \"id=\$consumerSubnetId\" --bandwidth-in-gbps 0 --capacity-provider \"id=\$providerId\""

echo ""
echo "# 6. Verify the saved consumer"
run_cmd "az network virtual-network-appliance show --name \"$CONSUMER_VNA\" --resource-group \"$RG\" --output json"

echo ""
echo "# 7. Safe cleanup order: ALWAYS stop traffic and delete consumers BEFORE provider"
echo "#    (Not executed automatically even when EXECUTE=1; run manually when done.)"
echo "  az network virtual-network-appliance delete --name \"$CONSUMER_VNA\" --resource-group \"$RG\" --yes"
echo "  az network virtual-network-appliance delete --name \"$PROVIDER_VNA\" --resource-group \"$RG\" --yes"
