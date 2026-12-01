#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure ExpressRoute Virtual Network Gateways.
#
# COST AND SAFETY WARNING:
# - EXECUTE defaults to 0 (dry-run mode). Commands are ONLY printed unless you run:
#     EXECUTE=1 ./cli-walkthrough.sh
# - Do NOT create or resize a production ExpressRoute gateway from this lab.
# - Do NOT attach this lab to a production ExpressRoute circuit or production virtual network.
# - ExpressRoute gateways and circuits can be expensive.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-er-gw-lab}"
LOCATION="${LOCATION:-eastus}"
VNET_NAME="${VNET_NAME:-vnet-er-gw-lab}"
VNET_PREFIX="${VNET_PREFIX:-10.240.0.0/16}"
GW_SUBNET_PREFIX="${GW_SUBNET_PREFIX:-10.240.255.0/26}"
WORKLOAD_PREFIX="${WORKLOAD_PREFIX:-10.240.1.0/24}"
GW_NAME="${GW_NAME:-ergw-lab-01}"
GW_SKU="${GW_SKU:-ErGw1AZ}"

run_cmd() {
  echo "+ $*"
  if [ "$EXECUTE" = "1" ]; then
    "$@"
  fi
}

echo "=================================================================="
echo "Azure ExpressRoute Virtual Network Gateway CLI Walkthrough"
echo "Mode: $([ "$EXECUTE" = "1" ] && echo 'LIVE EXECUTION (BILLABLE)' || echo 'DRY-RUN (EXECUTE=0, NO CHANGES)')"
echo "=================================================================="
echo ""

echo "# 1. Create an isolated lab resource group"
run_cmd az group create --name "$RG" --location "$LOCATION"
echo ""

echo "# 2. Create the isolated virtual network and a sample workload subnet"
run_cmd az network vnet create \
  --resource-group "$RG" \
  --name "$VNET_NAME" \
  --location "$LOCATION" \
  --address-prefixes "$VNET_PREFIX" \
  --subnet-name snet-workload \
  --subnet-prefixes "$WORKLOAD_PREFIX"
echo ""

echo "# 3. Create the mandatory GatewaySubnet (/27 or larger; /26 shown for 16-circuit headroom)"
echo "#    Never attach an NSG or 0.0.0.0/0 UDR to GatewaySubnet."
run_cmd az network vnet subnet create \
  --resource-group "$RG" \
  --vnet-name "$VNET_NAME" \
  --name GatewaySubnet \
  --address-prefixes "$GW_SUBNET_PREFIX"
echo ""

echo "# 4. Create the ExpressRoute virtual network gateway (can take 45+ minutes)"
echo "#    Note: Official docs state Microsoft auto-assigns a Standard Public IP for standard gateways."
echo "#    Do NOT pass VPN Gateway SKUs (such as VpnGw1/VpnGw2AZ) for --gateway-type ExpressRoute."
run_cmd az network vnet-gateway create \
  --resource-group "$RG" \
  --name "$GW_NAME" \
  --location "$LOCATION" \
  --vnet "$VNET_NAME" \
  --gateway-type ExpressRoute \
  --sku "$GW_SKU"
echo ""

echo "# 5. Verify gateway state, SKU, and provisioning status"
run_cmd az network vnet-gateway show \
  --resource-group "$RG" \
  --name "$GW_NAME" \
  --query "{name:name, gatewayType:gatewayType, sku:sku.name, provisioningState:provisioningState, remoteVnetTraffic:allowRemoteVnetTraffic, virtualWanTraffic:allowVirtualWanTraffic}" \
  --output table
echo ""

echo "# 6. Tear down the isolated lab resource group when finished (avoid ongoing gateway charges)"
echo "#    Before deleting a gateway, ensure no ExpressRoute circuit connections remain attached."
run_cmd az group delete --name "$RG" --yes --no-wait
