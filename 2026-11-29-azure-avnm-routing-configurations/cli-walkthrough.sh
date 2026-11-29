#!/usr/bin/env bash
# ==============================================================================
# Azure CLI walkthrough for Azure Virtual Network Manager Routing Configurations
# Safe-by-default: commands are printed unless RUN_LAB=1 is exported.
# ==============================================================================
set -euo pipefail

RG="${RG:-rg-avnm-routing-lab}"
LOCATION="${LOCATION:-westus2}"
MANAGER="${MANAGER:-avnm-routing-lab}"
GROUP="${GROUP:-ng-spokes-routing}"
CONFIG_ID="${CONFIG_ID:-/subscriptions/<SUBSCRIPTION_ID>/resourceGroups/${RG}/providers/Microsoft.Network/networkManagers/${MANAGER}/routingConfigurations/rc-central-udr}"

echo "=== 1. Check active Routing deployments ==="
echo "az network manager list-deploy-status --resource-group ${RG} --network-manager-name ${MANAGER} --deployment-types Routing --regions ${LOCATION}"

echo ""
echo "=== 2. Commit (deploy) a Routing configuration to ${LOCATION} ==="
echo "az network manager post-commit \\"
echo "  --resource-group ${RG} \\"
echo "  --name ${MANAGER} \\"
echo "  --commit-type Routing \\"
echo "  --configuration-ids \"${CONFIG_ID}\" \\"
echo "  --target-locations ${LOCATION}"

echo ""
echo "=== 3. Verify subnets and associated route tables ==="
echo "az network vnet subnet show --resource-group ${RG} --vnet-name vnet-001 --name snet-workload --query '{subnet:name, routeTable:routeTable.id}'"
echo "az network vnet subnet show --resource-group ${RG} --vnet-name vnet-002 --name snet-workload --query '{subnet:name, routeTable:routeTable.id}'"

echo ""
echo "=== 4. Undeploy (empty configuration-ids) before teardown ==="
echo "az network manager post-commit \\"
echo "  --resource-group ${RG} \\"
echo "  --name ${MANAGER} \\"
echo "  --commit-type Routing \\"
echo "  --configuration-ids \"\" \\"
echo "  --target-locations ${LOCATION}"
