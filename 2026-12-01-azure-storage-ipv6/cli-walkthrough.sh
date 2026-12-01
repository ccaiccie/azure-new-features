#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for IPv6 Support for Azure Storage (Public Preview).
# Dry-run by default: EXECUTE=0 prints every command without running it.
# To run against a NON-PRODUCTION subscription, export EXECUTE=1 and set your variables.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
SUBSCRIPTION_ID="${SUBSCRIPTION_ID:-00000000-0000-0000-0000-000000000000}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-storage-ipv6-lab}"
STORAGE_ACCOUNT="${STORAGE_ACCOUNT:-stipv6lab000000}"
ALLOWED_IPV6_PREFIX="${ALLOWED_IPV6_PREFIX:-2001:db8:10::/48}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Azure Storage IPv6 Public Preview CLI Walkthrough ==="
echo "Mode: $( [[ "$EXECUTE" == "1" ]] && echo "LIVE EXECUTION (EXECUTE=1)" || echo "DRY-RUN ONLY (EXECUTE=0)" )"
echo "WARNING: Never enable a public preview IPv6 endpoint on a production storage account."
echo ""

echo "# Step 1: Select subscription and register AllowPublishingIPv6Endpoints"
run_cmd az account set --subscription "$SUBSCRIPTION_ID"
run_cmd az feature register --namespace Microsoft.Storage --name AllowPublishingIPv6Endpoints
run_cmd az feature show --namespace Microsoft.Storage --name AllowPublishingIPv6Endpoints --query "{name:name,state:properties.state}" -o table

echo ""
echo "# Step 2: Wait until RegistrationState is Registered, then enable publishIpv6Endpoint on the StorageV2 account"
run_cmd az storage account update \
  --resource-group "$RESOURCE_GROUP" \
  --name "$STORAGE_ACCOUNT" \
  --publish-ipv6-endpoint=true

echo ""
echo "# Step 3: Verify default-deny firewall posture (do NOT add VNet service endpoint rules)"
run_cmd az storage account show \
  --resource-group "$RESOURCE_GROUP" \
  --name "$STORAGE_ACCOUNT" \
  --query "{kind:kind,routing:routingPreference.routingChoice,defaultAction:networkRuleSet.defaultAction,vnetRules:length(networkRuleSet.virtualNetworkRules)}" \
  -o table

echo ""
echo "# Step 4: Inspect DNS AAAA resolution for the dedicated -ipv6 Blob endpoint"
run_cmd dig AAAA "${STORAGE_ACCOUNT}-ipv6.blob.core.windows.net" +short

echo ""
echo "# Step 5: Test native IPv6 HTTPS reachability (HTTP status check only, no anonymous data)"
run_cmd curl -6 -I "https://${STORAGE_ACCOUNT}-ipv6.blob.core.windows.net/"

echo ""
echo "# Step 6: Optional cleanup / disable IPv6 endpoint when finished"
run_cmd az storage account update \
  --resource-group "$RESOURCE_GROUP" \
  --name "$STORAGE_ACCOUNT" \
  --publish-ipv6-endpoint=false

echo ""
echo "Done. (Placeholder IPv6 prefix for firewall documentation reference: ${ALLOWED_IPV6_PREFIX})"
