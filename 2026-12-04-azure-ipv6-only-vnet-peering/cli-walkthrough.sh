#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for IPv6-Only VNet Peering (Public Preview).
# Dry-run by default: EXECUTE=0 prints every official command without touching Azure.
# To run against your own non-production subscription:
#   SUBSCRIPTION_ID="<your-sub-id>" RESOURCE_GROUP="rg-ipv6-peering-demo" EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
SUBSCRIPTION_ID="${SUBSCRIPTION_ID:-<subscription-id>}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-ipv6-peering-demo}"
VNET1_NAME="${VNET1_NAME:-VNet1}"
VNET2_NAME="${VNET2_NAME:-VNet2}"

run() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure IPv6-Only VNet Peering (Public Preview) CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute against Azure)"
echo

echo "--- Step 1: Register preview feature AllowVnetIPv6OnlyPeering (once per participating subscription) ---"
run az account set --subscription "$SUBSCRIPTION_ID"
run az feature register --namespace Microsoft.Network --name AllowVnetIPv6OnlyPeering
run az provider register --namespace Microsoft.Network
run az feature show \
  --namespace Microsoft.Network \
  --name AllowVnetIPv6OnlyPeering \
  --query properties.state \
  --output tsv
echo "# Wait until state returns: Registered (not Registering or NotRegistered)"
echo

echo "--- Step 2: Look up VNet resource IDs ---"
if [[ "$EXECUTE" == "1" ]]; then
  VNET1_ID="$(az network vnet show --subscription "$SUBSCRIPTION_ID" --resource-group "$RESOURCE_GROUP" --name "$VNET1_NAME" --query id --output tsv)"
  VNET2_ID="$(az network vnet show --subscription "$SUBSCRIPTION_ID" --resource-group "$RESOURCE_GROUP" --name "$VNET2_NAME" --query id --output tsv)"
else
  VNET1_ID="/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RESOURCE_GROUP}/providers/Microsoft.Network/virtualNetworks/${VNET1_NAME}"
  VNET2_ID="/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RESOURCE_GROUP}/providers/Microsoft.Network/virtualNetworks/${VNET2_NAME}"
  echo "[DRY-RUN] az network vnet show --subscription \"$SUBSCRIPTION_ID\" --resource-group \"$RESOURCE_GROUP\" --name \"$VNET1_NAME\" --query id --output tsv"
  echo "[DRY-RUN] az network vnet show --subscription \"$SUBSCRIPTION_ID\" --resource-group \"$RESOURCE_GROUP\" --name \"$VNET2_NAME\" --query id --output tsv"
fi
echo

echo "--- Step 3: Create IPv6-only peering in BOTH directions ---"
run az network vnet peering create \
  --subscription "$SUBSCRIPTION_ID" \
  --name "${VNET1_NAME}-to-${VNET2_NAME}" \
  --resource-group "$RESOURCE_GROUP" \
  --vnet-name "$VNET1_NAME" \
  --remote-vnet "$VNET2_ID" \
  --enable-only-ipv6 true \
  --allow-vnet-access true

run az network vnet peering create \
  --subscription "$SUBSCRIPTION_ID" \
  --name "${VNET2_NAME}-to-${VNET1_NAME}" \
  --resource-group "$RESOURCE_GROUP" \
  --vnet-name "$VNET2_NAME" \
  --remote-vnet "$VNET1_ID" \
  --enable-only-ipv6 true \
  --allow-vnet-access true
echo

echo "--- Step 4: Validate peeringState=Connected and enableOnlyIpv6=true ---"
run az network vnet peering show \
  --subscription "$SUBSCRIPTION_ID" \
  --resource-group "$RESOURCE_GROUP" \
  --vnet-name "$VNET1_NAME" \
  --name "${VNET1_NAME}-to-${VNET2_NAME}" \
  --query "{peeringState:peeringState, enableOnlyIpv6:enableOnlyIpv6}" \
  --output table

run az network vnet peering show \
  --subscription "$SUBSCRIPTION_ID" \
  --resource-group "$RESOURCE_GROUP" \
  --vnet-name "$VNET2_NAME" \
  --name "${VNET2_NAME}-to-${VNET1_NAME}" \
  --query "{peeringState:peeringState, enableOnlyIpv6:enableOnlyIpv6}" \
  --output table
echo

echo "--- PowerShell equivalent (reference) ---"
cat <<'EOF'
# Add-AzVirtualNetworkPeering -Name "VNet1-to-VNet2" -VirtualNetwork $vnet1 -RemoteVirtualNetworkId $vnet2.Id -EnableOnlyIPv6Peering $true
# Add-AzVirtualNetworkPeering -Name "VNet2-to-VNet1" -VirtualNetwork $vnet2 -RemoteVirtualNetworkId $vnet1.Id -EnableOnlyIPv6Peering $true
#
# Connectivity validation from a VM (do not rely on ping / ICMPv6):
# Test-NetConnection fd00:db8:1:1::4 -Port 3389
# Test-NetConnection 10.1.1.4 -Port 3389   # IPv4 is not peered (watch for local overlap hits)
EOF
echo

echo "--- Step 5: Clean up (delete both directions; also required to change peering mode) ---"
echo "[DRY-RUN] az network vnet peering delete --subscription \"$SUBSCRIPTION_ID\" --resource-group \"$RESOURCE_GROUP\" --vnet-name \"$VNET1_NAME\" --name \"${VNET1_NAME}-to-${VNET2_NAME}\""
echo "[DRY-RUN] az network vnet peering delete --subscription \"$SUBSCRIPTION_ID\" --resource-group \"$RESOURCE_GROUP\" --vnet-name \"$VNET2_NAME\" --name \"${VNET2_NAME}-to-${VNET1_NAME}\""
