#!/usr/bin/env bash
# Official Azure CLI workflow for Azure Virtual Network TAP
# Based on: https://learn.microsoft.com/en-us/azure/virtual-network/tutorial-tap-virtual-network-cli
#
# Review every variable before running. Resources created by the rollout
# commands bill until deleted.

set -euo pipefail

RG="${RG:-rg-vnet-tap-lab}"
LOCATION="${LOCATION:-eastus2}"
TAP_NAME="${TAP_NAME:-vtap-lab-collector}"
COLLECTOR_NIC="${COLLECTOR_NIC:-nic-collector-nva}"
SOURCE_NIC="${SOURCE_NIC:-nic-source-vm}"
SOURCE_VM="${SOURCE_VM:-vm-source-workload}"
VTAP_CONFIG_NAME="${VTAP_CONFIG_NAME:-vtap-cfg-source}"
VXLAN_PORT="${VXLAN_PORT:-4789}"

# 0. Install the official Virtual Network TAP Azure CLI extension
az extension add -n virtual-network-tap --upgrade

# 1. Confirm subscription and register Microsoft.Network provider
SUBSCRIPTION_ID=$(az account show --query id --out tsv)
az account set --subscription "$SUBSCRIPTION_ID"
az provider register --namespace Microsoft.Network --subscription "$SUBSCRIPTION_ID"

# 2. Look up collector NIC IP configuration ID (or use ILB frontend IP config)
COLLECTOR_IP_CONFIG_ID=$(az network nic ip-config show \
  --name ipconfig1 \
  --nic-name "$COLLECTOR_NIC" \
  --resource-group "$RG" \
  --query id \
  --out tsv)

# 3. Create the Virtual Network TAP resource
az network vnet tap create \
  --resource-group "$RG" \
  --name "$TAP_NAME" \
  --destination "$COLLECTOR_IP_CONFIG_ID" \
  --port "$VXLAN_PORT" \
  --location "$LOCATION"

az network vnet tap show \
  --resource-group "$RG" \
  --name "$TAP_NAME"

# 4. Public Preview one-time FastPath prerequisite:
#    After deploying the Virtual Network TAP resource, stop (deallocate)
#    and start the source VM once before attaching the NIC TAP configuration.
az vm deallocate --resource-group "$RG" --name "$SOURCE_VM"
az vm start --resource-group "$RG" --name "$SOURCE_VM"

# 5. Attach the TAP configuration to the monitored source VM NIC
TAP_ID=$(az network vnet tap show \
  --name "$TAP_NAME" \
  --resource-group "$RG" \
  --query id \
  --out tsv)

az network nic vtap-config create \
  --resource-group "$RG" \
  --nic "$SOURCE_NIC" \
  --vnet-tap "$TAP_ID" \
  --name "$VTAP_CONFIG_NAME" \
  --subscription "$SUBSCRIPTION_ID"

az network nic vtap-config show \
  --resource-group "$RG" \
  --nic-name "$SOURCE_NIC" \
  --name "$VTAP_CONFIG_NAME" \
  --subscription "$SUBSCRIPTION_ID"

# 6. Verify mirrored VXLAN packets on the collector VM (run inside collector VM):
#    sudo tcpdump -i eth0 -n udp port 4789 -c 20

# 7. Cleanup / teardown commands (run when finished to stop billing):
# az network nic vtap-config delete \
#   --resource-group "$RG" \
#   --nic "$SOURCE_NIC" \
#   --name "$VTAP_CONFIG_NAME" \
#   --subscription "$SUBSCRIPTION_ID"
#
# az network vnet tap delete \
#   --resource-group "$RG" \
#   --name "$TAP_NAME"
