#!/usr/bin/env bash
# Matching Azure CLI walkthrough for Azure Route Server.
# SAFE BY DEFAULT: prints commands without executing them unless you pass --execute.
# WARNING: Creating an Azure Route Server and Standard Public IP incurs hourly charges until deleted.

set -euo pipefail

EXECUTE=false
if [[ "${1:-}" == "--execute" ]]; then
  EXECUTE=true
fi

RG="rg-routeserver-lab"
LOCATION="eastus"
VNET="vnet-hub-rs"
RS_NAME="ars-hub-lab"
PIP_NAME="pip-ars-hub-lab"
PEER_NAME="peer-nva-hub-01"
PEER_ASN="65001"
PEER_IP="10.10.0.4"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "true" ]]; then
    "$@"
  fi
}

echo "=== Azure Route Server CLI Walkthrough (execute=${EXECUTE}) ==="
echo

echo "# 1. Create resource group"
run_cmd az group create --name "$RG" --location "$LOCATION"

echo "# 2. Create hub VNet with dedicated RouteServerSubnet (/26 minimum per current Microsoft Learn docs)"
run_cmd az network vnet create \
  --resource-group "$RG" \
  --name "$VNET" \
  --address-prefixes 10.10.0.0/16 \
  --subnet-name RouteServerSubnet \
  --subnet-prefixes 10.10.1.0/26

echo "# 3. Create NVA subnet"
run_cmd az network vnet subnet create \
  --resource-group "$RG" \
  --vnet-name "$VNET" \
  --name snet-nva \
  --address-prefixes 10.10.0.0/24

echo "# 4. Create Standard Static IPv4 Public IP (required for Route Server management)"
run_cmd az network public-ip create \
  --resource-group "$RG" \
  --name "$PIP_NAME" \
  --sku Standard \
  --version IPv4

echo "# 5. Create Azure Route Server (takes up to 30-60 minutes; bills hourly until deleted)"
if [[ "$EXECUTE" == "true" ]]; then
  SUBNET_ID=$(az network vnet subnet show \
    --name RouteServerSubnet \
    --resource-group "$RG" \
    --vnet-name "$VNET" \
    --query id -o tsv)
else
  SUBNET_ID="<RouteServerSubnet-resource-id>"
fi

run_cmd az network routeserver create \
  --name "$RS_NAME" \
  --resource-group "$RG" \
  --hosted-subnet "$SUBNET_ID" \
  --public-ip-address "$PIP_NAME"

echo "# 6. Add BGP peering to NVA (also configure multi-hop eBGP on NVA to BOTH Route Server IPs, remote-as 65515)"
run_cmd az network routeserver peering create \
  --name "$PEER_NAME" \
  --peer-ip "$PEER_IP" \
  --peer-asn "$PEER_ASN" \
  --routeserver "$RS_NAME" \
  --resource-group "$RG"

echo "# 7. Retrieve virtualRouterAsn (65515) and both virtualRouterIps for NVA configuration"
run_cmd az network routeserver show \
  --resource-group "$RG" \
  --name "$RS_NAME"

echo "# 8. Optional: enable branch-to-branch transit and/or adjust routing preference"
run_cmd az network routeserver update \
  --name "$RS_NAME" \
  --resource-group "$RG" \
  --allow-b2b-traffic true \
  --hub-routing-preference ASPath

echo "# 9. Verify routes learned from and advertised to the NVA peer"
run_cmd az network routeserver peering list-learned-routes \
  --name "$PEER_NAME" \
  --routeserver "$RS_NAME" \
  --resource-group "$RG"

run_cmd az network routeserver peering list-advertised-routes \
  --name "$PEER_NAME" \
  --routeserver "$RS_NAME" \
  --resource-group "$RG"

echo "# 10. Inspect Route Server effective routes (requires Azure CLI 2.55.0+ and virtual-wan extension)"
run_cmd az network vhub get-effective-routes \
  --resource-group "$RG" \
  --name "$RS_NAME" \
  --output json

echo "# 11. Inspect a workload VM NIC's effective routes (replace <vm-nic-name>)"
echo "+ az network nic show-effective-route-table --resource-group $RG --name <vm-nic-name> --output table"

echo
echo "=== CLEANUP / TEARDOWN COMMANDS (stops hourly billing) ==="
echo "az network routeserver peering delete --name $PEER_NAME --routeserver $RS_NAME --resource-group $RG --yes"
echo "az network routeserver delete --name $RS_NAME --resource-group $RG --yes"
echo "az group delete --name $RG --yes --no-wait"
