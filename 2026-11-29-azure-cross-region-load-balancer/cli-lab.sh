#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Cross-region (Global-tier) Load Balancer.
# Default DRY_RUN=true prints every command without creating billable resources.
# To execute against your active Azure CLI subscription: DRY_RUN=false ./cli-lab.sh
set -euo pipefail

DRY_RUN="${DRY_RUN:-true}"
PREFIX="${PREFIX:-nt-crlb-cli}"
HOME_REGION="${HOME_REGION:-eastus2}"
REGION_1="${REGION_1:-eastus}"
REGION_2="${REGION_2:-westus2}"

RG_R1="${PREFIX}-r1-rg"
RG_R2="${PREFIX}-r2-rg"
RG_GLOBAL="${PREFIX}-global-rg"

run() {
  if [[ "$DRY_RUN" == "true" ]]; then
    echo "[DRY-RUN] $*"
  else
    echo "+ $*"
    "$@"
  fi
}

echo "=== Step 1: Create Resource Groups ==="
run az group create --name "$RG_R1" --location "$REGION_1"
run az group create --name "$RG_R2" --location "$REGION_2"
run az group create --name "$RG_GLOBAL" --location "$HOME_REGION"

echo "=== Step 2: Create Regional Standard Load Balancers (Region 1 & Region 2) ==="
run az network lb create \
  --resource-group "$RG_R1" \
  --name "${PREFIX}-r1-lb" \
  --location "$REGION_1" \
  --sku Standard \
  --frontend-ip-name r1-frontend \
  --backend-pool-name r1-backend-pool \
  --public-ip-address "${PREFIX}-r1-pip" \
  --public-ip-sku Standard \
  --public-ip-address-allocation Static

run az network lb probe create \
  --resource-group "$RG_R1" \
  --lb-name "${PREFIX}-r1-lb" \
  --name r1-tcp-probe \
  --protocol tcp \
  --port 80 \
  --interval 5

run az network lb rule create \
  --resource-group "$RG_R1" \
  --lb-name "${PREFIX}-r1-lb" \
  --name r1-http-rule \
  --protocol tcp \
  --frontend-port 80 \
  --backend-port 80 \
  --frontend-ip-name r1-frontend \
  --backend-pool-name r1-backend-pool \
  --probe-name r1-tcp-probe

run az network lb create \
  --resource-group "$RG_R2" \
  --name "${PREFIX}-r2-lb" \
  --location "$REGION_2" \
  --sku Standard \
  --frontend-ip-name r2-frontend \
  --backend-pool-name r2-backend-pool \
  --public-ip-address "${PREFIX}-r2-pip" \
  --public-ip-sku Standard \
  --public-ip-address-allocation Static

run az network lb probe create \
  --resource-group "$RG_R2" \
  --lb-name "${PREFIX}-r2-lb" \
  --name r2-tcp-probe \
  --protocol tcp \
  --port 80 \
  --interval 5

run az network lb rule create \
  --resource-group "$RG_R2" \
  --lb-name "${PREFIX}-r2-lb" \
  --name r2-http-rule \
  --protocol tcp \
  --frontend-port 80 \
  --backend-port 80 \
  --frontend-ip-name r2-frontend \
  --backend-pool-name r2-backend-pool \
  --probe-name r2-tcp-probe

echo "=== Step 3: Create Cross-region (Global-tier) Load Balancer in Home Region ==="
run az network cross-region-lb create \
  --name "${PREFIX}-global-lb" \
  --resource-group "$RG_GLOBAL" \
  --location "$HOME_REGION" \
  --frontend-ip-name global-frontend \
  --backend-pool-name global-backend-pool \
  --public-ip-address "${PREFIX}-global-pip" \
  --public-ip-address-allocation Static

echo "=== Step 4: Attach Regional LB Frontends to Global Backend Pool ==="
if [[ "$DRY_RUN" == "true" ]]; then
  echo "[DRY-RUN] R1_FE_ID=\$(az network lb frontend-ip show --resource-group $RG_R1 --lb-name ${PREFIX}-r1-lb --name r1-frontend --query id -o tsv)"
  echo "[DRY-RUN] R2_FE_ID=\$(az network lb frontend-ip show --resource-group $RG_R2 --lb-name ${PREFIX}-r2-lb --name r2-frontend --query id -o tsv)"
  R1_FE_ID="<regional-r1-frontend-ip-id>"
  R2_FE_ID="<regional-r2-frontend-ip-id>"
else
  R1_FE_ID=$(az network lb frontend-ip show --resource-group "$RG_R1" --lb-name "${PREFIX}-r1-lb" --name r1-frontend --query id -o tsv)
  R2_FE_ID=$(az network lb frontend-ip show --resource-group "$RG_R2" --lb-name "${PREFIX}-r2-lb" --name r2-frontend --query id -o tsv)
fi

run az network cross-region-lb address-pool address add \
  --resource-group "$RG_GLOBAL" \
  --lb-name "${PREFIX}-global-lb" \
  --pool-name global-backend-pool \
  --name regional-lb-r1 \
  --frontend-ip-address "$R1_FE_ID"

run az network cross-region-lb address-pool address add \
  --resource-group "$RG_GLOBAL" \
  --lb-name "${PREFIX}-global-lb" \
  --pool-name global-backend-pool \
  --name regional-lb-r2 \
  --frontend-ip-address "$R2_FE_ID"

echo "=== Step 5: Create Global Load-Balancing Rule (Backend Port Matches Regional Frontend Port) ==="
run az network cross-region-lb rule create \
  --resource-group "$RG_GLOBAL" \
  --lb-name "${PREFIX}-global-lb" \
  --name global-http-rule \
  --protocol Tcp \
  --frontend-port 80 \
  --backend-port 80 \
  --frontend-ip-name global-frontend \
  --backend-pool-name global-backend-pool

echo "=== Step 6: Inspect & Cleanup ==="
echo "To inspect: az network cross-region-lb show -g $RG_GLOBAL -n ${PREFIX}-global-lb -o table"
echo "To delete ALL lab resources and stop billing:"
echo "  az group delete --name $RG_GLOBAL --yes --no-wait"
echo "  az group delete --name $RG_R1 --yes --no-wait"
echo "  az group delete --name $RG_R2 --yes --no-wait"
