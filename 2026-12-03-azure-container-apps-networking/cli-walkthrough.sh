#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Azure CLI walkthrough for Azure Container Apps Custom VNet
# Dry-run by default: EXECUTE=0 prints commands without calling Azure.
# To actually run against your own subscription, run: EXECUTE=1 ./cli-walkthrough.sh

EXECUTE="${EXECUTE:-0}"

RESOURCE_GROUP="${RESOURCE_GROUP:-rg-aca-net-lab}"
LOCATION="${LOCATION:-eastus}"
VNET_NAME="${VNET_NAME:-my-custom-vnet}"
SUBNET_NAME="${SUBNET_NAME:-infrastructure-subnet}"
ENVIRONMENT_NAME="${ENVIRONMENT_NAME:-cae-aca-net-lab}"
APP_NAME="${APP_NAME:-ca-quickstart-lab}"

run_cmd() {
  echo "+ $*"
  if [ "$EXECUTE" = "1" ]; then
    eval "$@"
  fi
}

echo "=== Azure Container Apps Custom VNet CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
if [ "$EXECUTE" != "1" ]; then
  echo "DRY-RUN MODE: no Azure resources will be created or modified."
fi

echo ""
echo "# 1. Install/upgrade Container Apps CLI extension and register providers"
run_cmd "az extension add --name containerapp --upgrade"
run_cmd "az provider register --namespace Microsoft.App"
run_cmd "az provider register --namespace Microsoft.OperationalInsights"
run_cmd "az provider register --namespace Microsoft.ContainerService"

echo ""
echo "# 2. Create Resource Group, custom VNet (10.0.0.0/16), and dedicated infrastructure subnet (10.0.0.0/23)"
run_cmd "az group create --name \"${RESOURCE_GROUP}\" --location \"${LOCATION}\""
run_cmd "az network vnet create --resource-group \"${RESOURCE_GROUP}\" --name \"${VNET_NAME}\" --location \"${LOCATION}\" --address-prefix 10.0.0.0/16"
run_cmd "az network vnet subnet create --resource-group \"${RESOURCE_GROUP}\" --vnet-name \"${VNET_NAME}\" --name \"${SUBNET_NAME}\" --address-prefixes 10.0.0.0/23"

echo ""
echo "# 3. Delegate the subnet to Microsoft.App/environments (required for Workload profiles; do NOT delegate for legacy Consumption-only)"
run_cmd "az network vnet subnet update --resource-group \"${RESOURCE_GROUP}\" --vnet-name \"${VNET_NAME}\" --name \"${SUBNET_NAME}\" --delegations Microsoft.App/environments"

echo ""
echo "# 4. Query the infrastructure subnet resource ID and create an internal Workload profiles environment"
if [ "$EXECUTE" = "1" ]; then
  INFRASTRUCTURE_SUBNET=$(az network vnet subnet show --resource-group "${RESOURCE_GROUP}" --vnet-name "${VNET_NAME}" --name "${SUBNET_NAME}" --query "id" -o tsv | tr -d '[:space:]')
else
  INFRASTRUCTURE_SUBNET="<infrastructure-subnet-resource-id>"
  echo "+ INFRASTRUCTURE_SUBNET=\$(az network vnet subnet show --resource-group \"${RESOURCE_GROUP}\" --vnet-name \"${VNET_NAME}\" --name \"${SUBNET_NAME}\" --query \"id\" -o tsv | tr -d '[:space:]')"
fi

run_cmd "az containerapp env create --name \"${ENVIRONMENT_NAME}\" --resource-group \"${RESOURCE_GROUP}\" --location \"${LOCATION}\" --infrastructure-subnet-resource-id \"${INFRASTRUCTURE_SUBNET}\" --internal-only"

echo ""
echo "# 5. Optional: check environment quotas / usage"
run_cmd "az containerapp env list-usages --resource-group \"${RESOURCE_GROUP}\" --name \"${ENVIRONMENT_NAME}\""

echo ""
echo "# 6. Cleanup (destroy resource group when finished)"
run_cmd "az group delete --name \"${RESOURCE_GROUP}\" --yes --no-wait"
