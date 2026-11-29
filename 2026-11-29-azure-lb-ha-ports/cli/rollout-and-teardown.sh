#!/usr/bin/env bash
# Safe reference script for deploying, verifying, and tearing down an
# Azure internal Standard Load Balancer with an HA Ports rule via Azure CLI.
#
# Review every variable before running. Deploying a Standard Load Balancer
# with an active rule incurs hourly rule and per-GB data-processing charges.
set -euo pipefail

RG="nt-haports-cli-rg"
LOC="eastus"
VNET="nt-haports-vnet"
SUBNET="nva-subnet"
LB="nt-haports-ilb"
FRONTEND="ilb-frontend"
BACKEND_POOL="nva-backend-pool"
PROBE="nva-health-probe"
RULE="ha-ports-all-flows"
LB_IP="10.20.1.10"

echo "=== 1. Create Resource Group and VNet ==="
az group create --name "$RG" --location "$LOC"

az network vnet create \
  --resource-group "$RG" \
  --name "$VNET" \
  --address-prefixes 10.20.0.0/16 \
  --subnet-name "$SUBNET" \
  --subnet-prefixes 10.20.1.0/24

echo "=== 2. Create Internal Standard Load Balancer ==="
az network lb create \
  --resource-group "$RG" \
  --name "$LB" \
  --sku Standard \
  --vnet-name "$VNET" \
  --subnet "$SUBNET" \
  --frontend-ip-name "$FRONTEND" \
  --private-ip-address "$LB_IP" \
  --backend-pool-name "$BACKEND_POOL"

echo "=== 3. Create Health Probe ==="
az network lb probe create \
  --resource-group "$RG" \
  --lb-name "$LB" \
  --name "$PROBE" \
  --protocol Tcp \
  --port 8080

echo "=== 4. Create HA Ports Load-Balancing Rule (All protocols, Port 0 -> 0) ==="
az network lb rule create \
  --resource-group "$RG" \
  --lb-name "$LB" \
  --name "$RULE" \
  --protocol All \
  --frontend-port 0 \
  --backend-port 0 \
  --frontend-ip-name "$FRONTEND" \
  --backend-pool-name "$BACKEND_POOL" \
  --probe-name "$PROBE" \
  --enable-floating-ip true

echo "=== 5. Verify Configuration ==="
az network lb show --resource-group "$RG" --name "$LB" --query "{name:name,sku:sku.name,frontendIp:frontendIPConfigurations[0].privateIPAddress}" -o table
az network lb rule list --resource-group "$RG" --lb-name "$LB" --query "[].{name:name,protocol:protocol,frontendPort:frontendPort,backendPort:backendPort,floatingIp:enableFloatingIP}" -o table

echo "=== 6. Tear Down (run when finished to stop billing) ==="
echo "To delete all lab resources, run:"
echo "  az group delete --name $RG --yes --no-wait"
