#!/usr/bin/env bash
# Safe Azure CLI walkthrough for Azure Private Subnets & Default Outbound Access.
# Run each step interactively in your own Azure subscription after `az login`.
#
# COST WARNING:
#   - Steps 1-4 (Resource Group, VNet, Private Subnet, Inspection) create NO
#     billable networking SKUs.
#   - Step 6 (OPT-IN) creates a Standard Public IP and Standard NAT Gateway,
#     which bill hourly (and per GB processed) until deleted in Step 7.

set -euo pipefail

RG="rg-private-subnet-cli-lab"
LOCATION="eastus"
VNET="vnet-private-subnet-cli-lab"
SUBNET="snet-workload-private"

# ---------------------------------------------------------------------------
# 1. Create free scaffolding: Resource Group + Virtual Network
# ---------------------------------------------------------------------------
az group create \
  --name "$RG" \
  --location "$LOCATION"

az network vnet create \
  --resource-group "$RG" \
  --name "$VNET" \
  --location "$LOCATION" \
  --address-prefixes 10.21.0.0/16

# ---------------------------------------------------------------------------
# 2. Create a Private Subnet explicitly (--default-outbound false)
# ---------------------------------------------------------------------------
az network vnet subnet create \
  --resource-group "$RG" \
  --vnet-name "$VNET" \
  --name "$SUBNET" \
  --address-prefixes 10.21.1.0/24 \
  --default-outbound false

# ---------------------------------------------------------------------------
# 3. Verify defaultOutboundAccess is false
# ---------------------------------------------------------------------------
az network vnet subnet show \
  --resource-group "$RG" \
  --vnet-name "$VNET" \
  --name "$SUBNET" \
  --query "{name:name, addressPrefix:addressPrefix, defaultOutboundAccess:defaultOutboundAccess}" \
  --output table

# ---------------------------------------------------------------------------
# 4. Migrating an EXISTING non-private subnet to private
# ---------------------------------------------------------------------------
# az network vnet subnet update \
#   --resource-group "<existing-rg>" \
#   --vnet-name "<existing-vnet>" \
#   --name "<existing-subnet>" \
#   --default-outbound false
#
# IMPORTANT (per Microsoft Learn):
# Existing VMs in the subnet MUST be stopped and deallocated before the change
# takes effect on their NICs (and clears the defaultOutboundConnectivityEnabled flag):
#   az vm deallocate --resource-group "<existing-rg>" --name "<vm-name>"
#   az vm start      --resource-group "<existing-rg>" --name "<vm-name>"

# ---------------------------------------------------------------------------
# 5. Inspect NICs in a subscription for defaultOutboundConnectivityEnabled
# ---------------------------------------------------------------------------
# az network nic list \
#   --query "[?defaultOutboundConnectivityEnabled==\`true\`].{name:name, rg:resourceGroup, defaultOutbound:defaultOutboundConnectivityEnabled}" \
#   --output table

# ---------------------------------------------------------------------------
# 6. OPT-IN BILLABLE STEP (commented out by default):
#    Add an explicit outbound method (Standard Public IP + Standard NAT Gateway)
# ---------------------------------------------------------------------------
# az network public-ip create \
#   --resource-group "$RG" \
#   --name "pip-ng-private-subnet-cli" \
#   --sku Standard \
#   --allocation-method Static
#
# az network nat gateway create \
#   --resource-group "$RG" \
#   --name "ng-private-subnet-cli" \
#   --public-ip-addresses "pip-ng-private-subnet-cli" \
#   --idle-timeout 4
#
# az network vnet subnet update \
#   --resource-group "$RG" \
#   --vnet-name "$VNET" \
#   --name "$SUBNET" \
#   --nat-gateway "ng-private-subnet-cli"

# ---------------------------------------------------------------------------
# 7. Cleanup (deletes the Resource Group and ALL resources inside it)
# ---------------------------------------------------------------------------
# az group delete --name "$RG" --yes --no-wait
