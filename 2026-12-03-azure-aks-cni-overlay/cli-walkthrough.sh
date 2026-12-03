#!/usr/bin/env bash
# Official-docs Azure CLI walkthrough for Azure CNI Overlay on AKS.
# SAFE BY DEFAULT: EXECUTE=0 prints commands without touching Azure or spending credits.
# Set EXECUTE=1 only if you intentionally want to create billable Azure resources.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
LOCATION="${LOCATION:-eastus2}"
RG="${RG:-rg-aks-overlay-lab}"
VNET="${VNET:-vnet-aks-overlay-lab}"
CLUSTER="${CLUSTER:-aks-overlay-lab}"
NODE_SUBNET="snet-aks-nodes"
POOL2_SUBNET="snet-aks-pool2"

run_cmd() {
  if [ "$EXECUTE" = "1" ]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure CNI Overlay AKS CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Cost Notice: Creating AKS, NAT Gateway, or Public IPs incurs Azure charges when EXECUTE=1."
echo

echo "--- Step 1: Resource Group and BYO VNet (Node Subnets Only) ---"
run_cmd az group create --name "$RG" --location "$LOCATION"
run_cmd az network vnet create \
  --resource-group "$RG" \
  --name "$VNET" \
  --location "$LOCATION" \
  --address-prefixes 10.224.0.0/16 \
  --subnet-name "$NODE_SUBNET" \
  --subnet-prefixes 10.224.0.0/24

run_cmd az network vnet subnet create \
  --resource-group "$RG" \
  --vnet-name "$VNET" \
  --name "$POOL2_SUBNET" \
  --address-prefixes 10.224.1.0/24

echo
echo "--- Step 2: Create Azure CNI Overlay AKS Cluster ---"
NODE_SUBNET_ID="/subscriptions/<SUBSCRIPTION_ID>/resourceGroups/${RG}/providers/Microsoft.Network/virtualNetworks/${VNET}/subnets/${NODE_SUBNET}"
POOL2_SUBNET_ID="/subscriptions/<SUBSCRIPTION_ID>/resourceGroups/${RG}/providers/Microsoft.Network/virtualNetworks/${VNET}/subnets/${POOL2_SUBNET}"

run_cmd az aks create \
  --resource-group "$RG" \
  --name "$CLUSTER" \
  --location "$LOCATION" \
  --network-plugin azure \
  --network-plugin-mode overlay \
  --vnet-subnet-id "$NODE_SUBNET_ID" \
  --pod-cidr 192.168.0.0/16 \
  --service-cidr 10.0.0.0/16 \
  --dns-service-ip 10.0.0.10 \
  --max-pods 250 \
  --generate-ssh-keys

echo
echo "--- Step 3: Add a Second Node Pool on a Dedicated VNet Subnet ---"
run_cmd az aks nodepool add \
  --resource-group "$RG" \
  --cluster-name "$CLUSTER" \
  --name pool2 \
  --node-count 1 \
  --mode User \
  --vnet-subnet-id "$POOL2_SUBNET_ID"

echo
echo "--- Step 4: Documented Egress Examples (Optional) ---"
echo "# Option A: BYO NAT Gateway (associate NAT Gateway with ${NODE_SUBNET} first):"
run_cmd az aks update \
  --resource-group "$RG" \
  --name "$CLUSTER" \
  --outbound-type userAssignedNATGateway

echo "# Option B: User-Defined Routing (attach route table with 0.0.0.0/0 -> VirtualAppliance first):"
run_cmd az aks update \
  --resource-group "$RG" \
  --name "$CLUSTER" \
  --outbound-type userDefinedRouting

echo
echo "--- Cleanup Reminder (when EXECUTE=1 was used) ---"
echo "[CLEANUP] az group delete --name ${RG} --yes --no-wait"
