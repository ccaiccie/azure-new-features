#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Application Security Groups (ASGs).
# Set RUN_APPLY=1 to execute resource creation; default mode prints commands only.

set -euo pipefail

RG="rg-asg-cli-lab"
LOC="eastus2"
VNET="vnet-asg-lab"
NSG="nsg-asg-lab"
RUN_APPLY="${RUN_APPLY:-0}"

run() {
  echo "+ $*"
  if [[ "$RUN_APPLY" == "1" ]]; then
    "$@"
  fi
}

echo "=== Step 1: Resource group, VNet, subnets, and NSG ==="
run az group create --name "$RG" --location "$LOC"
run az network vnet create --resource-group "$RG" --name "$VNET" --address-prefixes 10.40.0.0/16 --subnet-name snet-app-tier --subnet-prefixes 10.40.1.0/24
run az network vnet subnet create --resource-group "$RG" --vnet-name "$VNET" --name snet-data-tier --address-prefixes 10.40.2.0/24
run az network nsg create --resource-group "$RG" --name "$NSG" --location "$LOC"
run az network vnet subnet update --resource-group "$RG" --vnet-name "$VNET" --name snet-app-tier --network-security-group "$NSG"
run az network vnet subnet update --resource-group "$RG" --vnet-name "$VNET" --name snet-data-tier --network-security-group "$NSG"

echo "=== Step 2: Create Application Security Groups ==="
run az network asg create --resource-group "$RG" --name AsgWeb --location "$LOC"
run az network asg create --resource-group "$RG" --name AsgLogic --location "$LOC"
run az network asg create --resource-group "$RG" --name AsgDb --location "$LOC"

echo "=== Step 3: Create sample NICs in the same VNet and assign ASGs ==="
run az network nic create --resource-group "$RG" --name nic-web-01 --vnet-name "$VNET" --subnet snet-app-tier
run az network nic create --resource-group "$RG" --name nic-logic-01 --vnet-name "$VNET" --subnet snet-app-tier
run az network nic create --resource-group "$RG" --name nic-db-01 --vnet-name "$VNET" --subnet snet-data-tier

run az network nic ip-config update --resource-group "$RG" --nic-name nic-web-01 --name ipconfig1 --application-security-groups AsgWeb
run az network nic ip-config update --resource-group "$RG" --nic-name nic-logic-01 --name ipconfig1 --application-security-groups AsgLogic
run az network nic ip-config update --resource-group "$RG" --nic-name nic-db-01 --name ipconfig1 --application-security-groups AsgDb

echo "=== Step 4: Author ASG-based NSG rules ==="
run az network nsg rule create --resource-group "$RG" --nsg-name "$NSG" \
  --name Allow-HTTP-Inbound-Internet --priority 100 --direction Inbound --access Allow \
  --protocol Tcp --source-address-prefixes Internet --source-port-ranges '*' \
  --destination-asgs AsgWeb --destination-port-ranges 80

run az network nsg rule create --resource-group "$RG" --nsg-name "$NSG" \
  --name Allow-Database-BusinessLogic --priority 110 --direction Inbound --access Allow \
  --protocol Tcp --source-asgs AsgLogic --source-port-ranges '*' \
  --destination-asgs AsgDb --destination-port-ranges 1433

run az network nsg rule create --resource-group "$RG" --nsg-name "$NSG" \
  --name Deny-Database-All --priority 120 --direction Inbound --access Deny \
  --protocol '*' --source-address-prefixes '*' --source-port-ranges '*' \
  --destination-asgs AsgDb --destination-port-ranges 1433

echo "=== Step 5: Verify effective security rules (requires NIC attached to a running VM) ==="
echo "# Run after attaching a NIC to a VM:"
echo "az network nic list-effective-nsg --resource-group $RG --name nic-db-01 --output table"

echo "=== Step 6: Teardown ==="
echo "# Delete the entire lab resource group when finished:"
echo "az group delete --name $RG --yes --no-wait"
