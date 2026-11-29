#!/usr/bin/env bash
# Official Azure CLI walkthrough for Virtual Network Service Endpoint Policies (Azure Storage).
# Review every variable before running. Storage accounts and VMs incur standard Azure charges.
set -euo pipefail

RG="test-rg"
LOC="westus2"
VNET="vnet-1"
SUBNET="subnet-1"
NSG="nsg-1"
POLICY="service-endpoint-policy"
DEF="policy-definition"

# Replace with globally unique lowercase alphanumeric names (3-24 chars)
ALLOWED_SA="stsepallowdemo01"
DENIED_SA="stsepdenydemo01"

echo "1. Create resource group, VNet, and subnet with Microsoft.Storage service endpoint"
az group create --name "$RG" --location "$LOC"

az network vnet create \
  --name "$VNET" \
  --resource-group "$RG" \
  --address-prefix 10.0.0.0/16 \
  --subnet-name "$SUBNET" \
  --subnet-prefix 10.0.0.0/24

az network vnet subnet update \
  --vnet-name "$VNET" \
  --resource-group "$RG" \
  --name "$SUBNET" \
  --service-endpoints Microsoft.Storage

echo "2. Create NSG allowing outbound Storage and denying outbound Internet"
az network nsg create --resource-group "$RG" --name "$NSG"
az network vnet subnet update \
  --vnet-name "$VNET" \
  --name "$SUBNET" \
  --resource-group "$RG" \
  --network-security-group "$NSG"

az network nsg rule create \
  --resource-group "$RG" \
  --nsg-name "$NSG" \
  --name Allow-Storage-All \
  --access Allow \
  --protocol "*" \
  --direction Outbound \
  --priority 100 \
  --source-address-prefix "VirtualNetwork" \
  --source-port-range "*" \
  --destination-address-prefix "Storage" \
  --destination-port-range "*"

az network nsg rule create \
  --resource-group "$RG" \
  --nsg-name "$NSG" \
  --name Deny-Internet-All \
  --access Deny \
  --protocol "*" \
  --direction Outbound \
  --priority 110 \
  --source-address-prefix "VirtualNetwork" \
  --source-port-range "*" \
  --destination-address-prefix "Internet" \
  --destination-port-range "*"

echo "3. Create two StorageV2 accounts and restrict both to subnet-1"
az storage account create --name "$ALLOWED_SA" --resource-group "$RG" --sku Standard_LRS --kind StorageV2
az storage account create --name "$DENIED_SA"  --resource-group "$RG" --sku Standard_LRS --kind StorageV2

az storage account update --name "$ALLOWED_SA" --resource-group "$RG" --default-action Deny
az storage account update --name "$DENIED_SA"  --resource-group "$RG" --default-action Deny

az storage account network-rule add --resource-group "$RG" --account-name "$ALLOWED_SA" --vnet-name "$VNET" --subnet "$SUBNET"
az storage account network-rule add --resource-group "$RG" --account-name "$DENIED_SA"  --vnet-name "$VNET" --subnet "$SUBNET"

echo "4. Create service endpoint policy and allow-list only ALLOWED_SA"
ALLOWED_ID=$(az storage account show --name "$ALLOWED_SA" --resource-group "$RG" --query id --output tsv)

az network service-endpoint policy create \
  --resource-group "$RG" \
  --name "$POLICY" \
  --location "$LOC"

az network service-endpoint policy-definition create \
  --resource-group "$RG" \
  --policy-name "$POLICY" \
  --name "$DEF" \
  --service "Microsoft.Storage" \
  --service-resources "$ALLOWED_ID"

echo "5. Associate policy with subnet-1 (upgrades Microsoft.Storage scope to global)"
az network vnet subnet update \
  --vnet-name "$VNET" \
  --resource-group "$RG" \
  --name "$SUBNET" \
  --service-endpoints Microsoft.Storage \
  --service-endpoint-policy "$POLICY"

echo "Done. Test from a VM in $SUBNET, then clean up with:"
echo "  az group delete --name $RG --yes --no-wait"
