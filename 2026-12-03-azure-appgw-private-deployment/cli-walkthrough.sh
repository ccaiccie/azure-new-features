#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Private Application Gateway v2 deployment.
# Dry-run mode is enabled by default (EXECUTE=0). No Azure resources are created unless
# you explicitly run: EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
LOCATION="${LOCATION:-eastus2}"
RG="${RG:-rg-appgw-private-lab}"
VNET="${VNET:-vnet-appgw-private-lab}"
APPGW_SUBNET="${APPGW_SUBNET:-snet-appgw-private}"
BACKEND_SUBNET="${BACKEND_SUBNET:-snet-backend}"
NSG_NAME="${NSG_NAME:-nsg-appgw-private}"
RT_NAME="${RT_NAME:-rt-appgw-private}"
APPGW_NAME="${APPGW_NAME:-appgw-private-lab}"
PRIVATE_IP="${PRIVATE_IP:-10.10.4.10}"
BACKEND_IP="${BACKEND_IP:-10.10.10.4}"
NVA_IP="${NVA_IP:-10.20.1.4}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Application Gateway v2 Private Deployment CLI Walkthrough ==="
echo "EXECUTE=$EXECUTE (set EXECUTE=1 to run against your active Azure subscription)"
echo ""

echo "--- Step 1: Register private deployment feature (optional if using Network Isolated tier in portal) ---"
run_cmd az feature register \
  --name EnableApplicationGatewayNetworkIsolation \
  --namespace Microsoft.Network

run_cmd az feature show \
  --name EnableApplicationGatewayNetworkIsolation \
  --namespace Microsoft.Network \
  --query "{name:name, state:properties.state}" -o table

echo ""
echo "--- Step 2: Create resource group, VNet, and delegated Application Gateway subnet ---"
run_cmd az group create --name "$RG" --location "$LOCATION"

run_cmd az network vnet create \
  --resource-group "$RG" \
  --name "$VNET" \
  --location "$LOCATION" \
  --address-prefixes 10.10.0.0/16 \
  --subnet-name "$BACKEND_SUBNET" \
  --subnet-prefixes 10.10.10.0/24

# Required as of May 5, 2025: delegate subnet to Microsoft.Network/applicationGateways
run_cmd az network vnet subnet create \
  --resource-group "$RG" \
  --vnet-name "$VNET" \
  --name "$APPGW_SUBNET" \
  --address-prefixes 10.10.4.0/24 \
  --delegations Microsoft.Network/applicationGateways

echo ""
echo "--- Step 3: Create restrictive NSG (no GatewayManager inbound, DenyAll outbound) ---"
run_cmd az network nsg create --resource-group "$RG" --name "$NSG_NAME" --location "$LOCATION"

run_cmd az network nsg rule create \
  --resource-group "$RG" --nsg-name "$NSG_NAME" --name AllowPrivateHttp \
  --priority 1028 --direction Inbound --access Allow --protocol Tcp \
  --source-address-prefixes VirtualNetwork --source-port-ranges '*' \
  --destination-address-prefixes 10.10.4.0/24 --destination-port-ranges 80

run_cmd az network nsg rule create \
  --resource-group "$RG" --nsg-name "$NSG_NAME" --name AllowLB \
  --priority 1045 --direction Inbound --access Allow --protocol '*' \
  --source-address-prefixes AzureLoadBalancer --source-port-ranges '*' \
  --destination-address-prefixes '*' --destination-port-ranges '*'

run_cmd az network nsg rule create \
  --resource-group "$RG" --nsg-name "$NSG_NAME" --name DenyAllInbound \
  --priority 4095 --direction Inbound --access Deny --protocol '*' \
  --source-address-prefixes '*' --source-port-ranges '*' \
  --destination-address-prefixes '*' --destination-port-ranges '*'

run_cmd az network nsg rule create \
  --resource-group "$RG" --nsg-name "$NSG_NAME" --name AllowToBackend \
  --priority 400 --direction Outbound --access Allow --protocol Tcp \
  --source-address-prefixes 10.10.4.0/24 --source-port-ranges '*' \
  --destination-address-prefixes "$BACKEND_IP" --destination-port-ranges 80

run_cmd az network nsg rule create \
  --resource-group "$RG" --nsg-name "$NSG_NAME" --name DenyAll \
  --priority 4096 --direction Outbound --access Deny --protocol '*' \
  --source-address-prefixes '*' --source-port-ranges '*' \
  --destination-address-prefixes '*' --destination-port-ranges '*'

run_cmd az network vnet subnet update \
  --resource-group "$RG" --vnet-name "$VNET" --name "$APPGW_SUBNET" \
  --network-security-group "$NSG_NAME"

echo ""
echo "--- Step 4: Optional UDR overriding 0.0.0.0/0 to a hub Virtual Appliance ---"
run_cmd az network route-table create --resource-group "$RG" --name "$RT_NAME" --location "$LOCATION"

run_cmd az network route-table route create \
  --resource-group "$RG" --route-table-name "$RT_NAME" --name DefaultToNVA \
  --address-prefix 0.0.0.0/0 --next-hop-type VirtualAppliance --next-hop-ip-address "$NVA_IP"

run_cmd az network vnet subnet update \
  --resource-group "$RG" --vnet-name "$VNET" --name "$APPGW_SUBNET" \
  --route-table "$RT_NAME"

echo ""
echo "--- Step 5: Create private-only Application Gateway v2 (BILLABLE when EXECUTE=1) ---"
run_cmd az network application-gateway create \
  --resource-group "$RG" \
  --name "$APPGW_NAME" \
  --location "$LOCATION" \
  --sku Standard_v2 \
  --min-capacity 1 \
  --max-capacity 2 \
  --vnet-name "$VNET" \
  --subnet "$APPGW_SUBNET" \
  --private-ip-address "$PRIVATE_IP" \
  --frontend-port 80 \
  --http-settings-port 80 \
  --http-settings-protocol Http \
  --servers "$BACKEND_IP" \
  --priority 100

echo ""
echo "--- Step 6: Inspect and update (verify private frontend, no public IP) ---"
run_cmd az network application-gateway show \
  --resource-group "$RG" --name "$APPGW_NAME" \
  --query "{name:name, sku:sku.name, frontends:frontendIpConfigurations[].{name:name, privateIP:privateIpAddress, publicIP:publicIpAddress}}" -o json

echo ""
echo "--- Step 7: Cleanup / teardown (uncomment or run manually after testing) ---"
echo "[TEARDOWN] az group delete --name $RG --yes --no-wait"
echo "[OPT-OUT ] az feature unregister --name EnableApplicationGatewayNetworkIsolation --namespace Microsoft.Network"
