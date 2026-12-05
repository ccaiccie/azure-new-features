#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Network Security Groups (NSGs).
# Dry-run by default: EXECUTE=0 prints the exact official Azure CLI commands without running them.
# To execute against your own authorized Azure subscription, run: EXECUTE=1 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"

RG_NAME="${RG_NAME:-rg-nsg-rules-lab-example}"
LOCATION="${LOCATION:-eastus2}"
VNET_NAME="${VNET_NAME:-vnet-nsg-rules-lab-example}"
SUBNET_NAME="${SUBNET_NAME:-snet-app-example}"
NSG_NAME="${NSG_NAME:-nsg-app-subnet-example}"
TRUSTED_CIDR="${TRUSTED_CIDR:-198.51.100.10/32}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure NSG CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Using RFC 5737 documentation ranges and placeholder names."

# 1. Create the resource group, VNet, and subnet (if not already present)
run_cmd az group create \
  --name "$RG_NAME" \
  --location "$LOCATION"

run_cmd az network vnet create \
  --resource-group "$RG_NAME" \
  --name "$VNET_NAME" \
  --location "$LOCATION" \
  --address-prefixes "192.0.2.0/24" \
  --subnet-name "$SUBNET_NAME" \
  --subnet-prefixes "192.0.2.0/26"

# 2. Create the Network Security Group
run_cmd az network nsg create \
  --resource-group "$RG_NAME" \
  --name "$NSG_NAME" \
  --location "$LOCATION"

# 3. Add an augmented inbound HTTPS rule (priority 100)
run_cmd az network nsg rule create \
  --resource-group "$RG_NAME" \
  --nsg-name "$NSG_NAME" \
  --name "AllowHttpsFromTrustedCidrs" \
  --priority 100 \
  --direction Inbound \
  --access Allow \
  --protocol Tcp \
  --source-address-prefixes "198.51.100.0/24" "203.0.113.0/24" \
  --source-port-ranges "*" \
  --destination-address-prefixes "192.0.2.0/26" \
  --destination-port-ranges "443" "8443"

# 4. Add a restricted SSH rule from a specific trusted CIDR (never 0.0.0.0/0 or Internet)
run_cmd az network nsg rule create \
  --resource-group "$RG_NAME" \
  --nsg-name "$NSG_NAME" \
  --name "AllowAdminFromTrustedCidr" \
  --priority 110 \
  --direction Inbound \
  --access Allow \
  --protocol Tcp \
  --source-address-prefixes "$TRUSTED_CIDR" \
  --source-port-ranges "*" \
  --destination-address-prefixes "192.0.2.0/26" \
  --destination-port-ranges "22"

# 5. Allow outbound HTTPS to regional Azure Storage using a Service Tag (priority 200)
run_cmd az network nsg rule create \
  --resource-group "$RG_NAME" \
  --nsg-name "$NSG_NAME" \
  --name "AllowRegionalStorageOutbound" \
  --priority 200 \
  --direction Outbound \
  --access Allow \
  --protocol Tcp \
  --source-address-prefixes "192.0.2.0/26" \
  --source-port-ranges "*" \
  --destination-address-prefixes "Storage.EastUS2" \
  --destination-port-ranges "443"

# 6. Override AllowInternetOutBound (65001) with an explicit Deny at priority 4096
run_cmd az network nsg rule create \
  --resource-group "$RG_NAME" \
  --nsg-name "$NSG_NAME" \
  --name "DenyInternetOutboundOverride" \
  --priority 4096 \
  --direction Outbound \
  --access Deny \
  --protocol "*" \
  --source-address-prefixes "*" \
  --source-port-ranges "*" \
  --destination-address-prefixes "Internet" \
  --destination-port-ranges "*"

# 7. Associate the NSG with the subnet
run_cmd az network vnet subnet update \
  --resource-group "$RG_NAME" \
  --vnet-name "$VNET_NAME" \
  --name "$SUBNET_NAME" \
  --network-security-group "$NSG_NAME"

# 8. Inspect rules (including default rules)
run_cmd az network nsg rule list \
  --resource-group "$RG_NAME" \
  --nsg-name "$NSG_NAME" \
  --include-default \
  --output table

# 9. Teardown (uncomment or run manually when finished)
# run_cmd az group delete --name "$RG_NAME" --yes --no-wait
