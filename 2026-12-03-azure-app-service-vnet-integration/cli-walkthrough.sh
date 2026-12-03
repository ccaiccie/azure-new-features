#!/usr/bin/env bash
# Official Azure CLI walkthrough for App Service Regional VNet Integration
# Safe by default: EXECUTE=0 prints commands without running them.
# Set EXECUTE=1 only when you intentionally want to run against your own Azure subscription.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"

RG="rg-appservice-vnet-lab"
LOCATION="westus2"
VNET="vnet-appservice-lab"
SNET_INTEGRATION="snet-appservice-integration"
APP_NAME="app-vnet-integration-lab-change-me"
PIP_NAME="pip-appservice-nat-lab"
NAT_GW_NAME="ngw-appservice-lab"

run_cmd() {
  if [ "$EXECUTE" = "1" ]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure App Service Regional VNet Integration CLI Walkthrough (EXECUTE=${EXECUTE}) ==="

# 1. Connect an existing App Service app to the delegated integration subnet
run_cmd az webapp vnet-integration add \
  --resource-group "$RG" \
  --name "$APP_NAME" \
  --vnet "$VNET" \
  --subnet "$SNET_INTEGRATION"

# 2. Recommended: route ALL outbound traffic (application + configuration) through VNet integration
run_cmd az resource update \
  --resource-group "$RG" \
  --name "$APP_NAME" \
  --resource-type "Microsoft.Web/sites" \
  --set properties.outboundVnetRouting.allTraffic=true

# 3. Alternative: route only application traffic, or selectively enable configuration routing
run_cmd az resource update \
  --resource-group "$RG" \
  --name "$APP_NAME" \
  --resource-type "Microsoft.Web/sites" \
  --set properties.outboundVnetRouting.applicationTraffic=true

run_cmd az resource update \
  --resource-group "$RG" \
  --name "$APP_NAME" \
  --resource-type "Microsoft.Web/sites" \
  --set properties.outboundVnetRouting.imagePullTraffic=true

run_cmd az resource update \
  --resource-group "$RG" \
  --name "$APP_NAME" \
  --resource-type "Microsoft.Web/sites" \
  --set properties.outboundVnetRouting.contentShareTraffic=true

run_cmd az resource update \
  --resource-group "$RG" \
  --name "$APP_NAME" \
  --resource-type "Microsoft.Web/sites" \
  --set properties.outboundVnetRouting.backupRestoreTraffic=true

run_cmd az resource update \
  --resource-group "$RG" \
  --name "$APP_NAME" \
  --resource-type "Microsoft.Web/sites" \
  --set properties.outboundVnetRouting.managedIdentityTraffic=true

# 4. Optional: attach an Azure NAT Gateway for a static outbound public IP and SNAT port scaling
run_cmd az network public-ip create \
  --resource-group "$RG" \
  --name "$PIP_NAME" \
  --location "$LOCATION" \
  --sku standard \
  --allocation static

run_cmd az network nat gateway create \
  --resource-group "$RG" \
  --name "$NAT_GW_NAME" \
  --location "$LOCATION" \
  --public-ip-addresses "$PIP_NAME" \
  --idle-timeout 10

run_cmd az network vnet subnet update \
  --resource-group "$RG" \
  --vnet-name "$VNET" \
  --name "$SNET_INTEGRATION" \
  --nat-gateway "$NAT_GW_NAME"

# 5. Cleanup order: always disconnect VNet integration before deleting the subnet or VNet
run_cmd az webapp vnet-integration remove \
  --resource-group "$RG" \
  --name "$APP_NAME"

echo "=== Walkthrough complete (EXECUTE=${EXECUTE}) ==="
