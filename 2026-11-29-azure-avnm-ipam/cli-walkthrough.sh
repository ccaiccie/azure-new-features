#!/usr/bin/env bash
# Official Azure CLI walkthrough for Azure Virtual Network Manager IPAM.
# Review every command before running. Do not attach VM NICs unless you intend to incur active-IP billing.

set -euo pipefail

RG="rg-avnm-ipam-cli-lab"
POOL_REGION="eastus"
VNET_REGION="westus2"
MANAGER="vnm-ipam-cli-lab"
ROOT_POOL="ipam-pool-root"
CHILD_POOL="ipam-pool-prod-west"
STATIC_CIDR="static-onprem-hq"
VNET="vnet-ipam-westus2-demo"

SUB_ID="$(az account show --query id -o tsv)"

# 1. Create resource group and network manager
az group create --name "$RG" --location "$POOL_REGION"

az network manager create \
  --name "$MANAGER" \
  --resource-group "$RG" \
  --location "$POOL_REGION" \
  --network-manager-scopes subscriptions="/subscriptions/${SUB_ID}" \
  --scope-accesses Connectivity

# 2. Create root IPAM pool (10.0.0.0/16)
az network manager ipam-pool create \
  --name "$ROOT_POOL" \
  --network-manager-name "$MANAGER" \
  --resource-group "$RG" \
  --location "$POOL_REGION" \
  --address-prefixes "10.0.0.0/16" \
  --display-name "Global-Root-IPAM-Pool"

# 3. Create child IPAM pool (10.0.16.0/20) under root pool
az network manager ipam-pool create \
  --name "$CHILD_POOL" \
  --network-manager-name "$MANAGER" \
  --resource-group "$RG" \
  --location "$POOL_REGION" \
  --parent-pool-name "$ROOT_POOL" \
  --address-prefixes "10.0.16.0/20" \
  --display-name "Prod-West-Child-Pool"

# 4. Reserve a static CIDR for on-premises or unsupported Azure resources
az network manager ipam-pool static-cidr create \
  --name "$STATIC_CIDR" \
  --pool-name "$ROOT_POOL" \
  --network-manager-name "$MANAGER" \
  --resource-group "$RG" \
  --address-prefixes "10.0.0.0/22"

# 5. Cross-region VNet creation drawing 256 IPs (/24) from the eastus child pool into westus2
CHILD_POOL_ID="$(az network manager ipam-pool show \
  --name "$CHILD_POOL" \
  --network-manager-name "$MANAGER" \
  --resource-group "$RG" \
  --query id -o tsv)"

az network vnet create \
  --resource-group "$RG" \
  --name "$VNET" \
  --location "$VNET_REGION" \
  --ipam-allocations "[0].number-of-ip-addresses=256" "[0].id=${CHILD_POOL_ID}"

# 6. Inspect pool usage and allocations
az network manager ipam-pool list-associated-resources \
  --name "$CHILD_POOL" \
  --network-manager-name "$MANAGER" \
  --resource-group "$RG"

# 7. Teardown (release VNet allocation first, then delete static CIDR, child pool, root pool, manager, RG)
az network vnet delete --resource-group "$RG" --name "$VNET"
az network manager ipam-pool static-cidr delete --name "$STATIC_CIDR" --pool-name "$ROOT_POOL" --network-manager-name "$MANAGER" --resource-group "$RG" --yes
az network manager ipam-pool delete --name "$CHILD_POOL" --network-manager-name "$MANAGER" --resource-group "$RG" --yes
az network manager ipam-pool delete --name "$ROOT_POOL" --network-manager-name "$MANAGER" --resource-group "$RG" --yes
az network manager delete --name "$MANAGER" --resource-group "$RG" --yes
az group delete --name "$RG" --yes --no-wait
