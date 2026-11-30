#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Azure CLI walkthrough for Azure DNS Private Resolver.
# By default RUN_APPLY=false prints commands only and creates ZERO resources.
# To actually execute against your signed-in Azure subscription:
#   RUN_APPLY=true bash azure-cli-walkthrough.sh
#
# COST WARNING:
# Inbound and outbound endpoints bill from creation until deletion
# ($180/month per endpoint, $2.50/month per forwarding ruleset, prorated hourly).
# Check https://azure.microsoft.com/en-us/pricing/details/dns/ before deploying.

RUN_APPLY="${RUN_APPLY:-false}"
RG="rg-dns-resolver-lab"
LOC="eastus"
VNET="vnet-hub-dns-lab"
IN_SUBNET="snet-dns-inbound"
OUT_SUBNET="snet-dns-outbound"
RESOLVER="dnspr-hub-lab"
IN_EP="in-hub-lab"
OUT_EP="out-hub-lab"
RULESET="ruleset-onprem-lab"
RULE="rule-onprem-corp"
VNET_LINK="link-hub-to-onprem-ruleset"
ONPREM_DOMAIN="corp.contoso.local."
ONPREM_DNS_IP="10.100.0.2"

run_cmd() {
  if [[ "$RUN_APPLY" == "true" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== 0. Ensure dns-resolver CLI extension is installed ==="
run_cmd az extension add --name dns-resolver

echo "=== 1. Create resource group, hub VNet, and delegated /28 subnets ==="
run_cmd az group create --name "$RG" --location "$LOC"
run_cmd az network vnet create --resource-group "$RG" --name "$VNET" --location "$LOC" --address-prefixes 10.10.0.0/16
run_cmd az network vnet subnet create --resource-group "$RG" --vnet-name "$VNET" --name "$IN_SUBNET" --address-prefixes 10.10.1.0/28 --delegations Microsoft.Network/dnsResolvers
run_cmd az network vnet subnet create --resource-group "$RG" --vnet-name "$VNET" --name "$OUT_SUBNET" --address-prefixes 10.10.2.0/28 --delegations Microsoft.Network/dnsResolvers

if [[ "$RUN_APPLY" == "true" ]]; then
  VNET_ID=$(az network vnet show -g "$RG" -n "$VNET" --query id -o tsv)
  IN_SUBNET_ID=$(az network vnet subnet show -g "$RG" --vnet-name "$VNET" -n "$IN_SUBNET" --query id -o tsv)
  OUT_SUBNET_ID=$(az network vnet subnet show -g "$RG" --vnet-name "$VNET" -n "$OUT_SUBNET" --query id -o tsv)
else
  VNET_ID="/subscriptions/<sub-id>/resourceGroups/$RG/providers/Microsoft.Network/virtualNetworks/$VNET"
  IN_SUBNET_ID="$VNET_ID/subnets/$IN_SUBNET"
  OUT_SUBNET_ID="$VNET_ID/subnets/$OUT_SUBNET"
fi

echo "=== 2. Create DNS Private Resolver and Inbound/Outbound Endpoints ==="
run_cmd az dns-resolver create \
  --resource-group "$RG" \
  --name "$RESOLVER" \
  --location "$LOC" \
  --id "$VNET_ID"

run_cmd az dns-resolver inbound-endpoint create \
  --resource-group "$RG" \
  --dns-resolver-name "$RESOLVER" \
  --name "$IN_EP" \
  --location "$LOC" \
  --ip-configurations "[{private-ip-allocation-method:\"Dynamic\",id:\"$IN_SUBNET_ID\"}]"

run_cmd az dns-resolver outbound-endpoint create \
  --resource-group "$RG" \
  --dns-resolver-name "$RESOLVER" \
  --name "$OUT_EP" \
  --location "$LOC" \
  --id "$OUT_SUBNET_ID"

if [[ "$RUN_APPLY" == "true" ]]; then
  OUT_EP_ID=$(az dns-resolver outbound-endpoint show -g "$RG" --dns-resolver-name "$RESOLVER" -n "$OUT_EP" --query id -o tsv)
else
  OUT_EP_ID="/subscriptions/<sub-id>/resourceGroups/$RG/providers/Microsoft.Network/dnsResolvers/$RESOLVER/outboundEndpoints/$OUT_EP"
fi

echo "=== 3. Create DNS Forwarding Ruleset, Rule, and VNet Link ==="
run_cmd az dns-resolver forwarding-ruleset create \
  --resource-group "$RG" \
  --name "$RULESET" \
  --location "$LOC" \
  --outbound-endpoints "[{id:\"$OUT_EP_ID\"}]"

run_cmd az dns-resolver forwarding-rule create \
  --resource-group "$RG" \
  --ruleset-name "$RULESET" \
  --name "$RULE" \
  --domain-name "$ONPREM_DOMAIN" \
  --forwarding-rule-state "Enabled" \
  --target-dns-servers "[{ip-address:\"$ONPREM_DNS_IP\",port:53}]"

run_cmd az dns-resolver vnet-link create \
  --resource-group "$RG" \
  --ruleset-name "$RULESET" \
  --name "$VNET_LINK" \
  --id "$VNET_ID"

echo ""
echo "=== TEARDOWN ORDER (Required: delete ruleset links and ruleset BEFORE outbound endpoint) ==="
echo "az dns-resolver vnet-link delete -g $RG --ruleset-name $RULESET -n $VNET_LINK --yes"
echo "az dns-resolver forwarding-ruleset delete -g $RG -n $RULESET --yes"
echo "az dns-resolver outbound-endpoint delete -g $RG --dns-resolver-name $RESOLVER -n $OUT_EP --yes"
echo "az dns-resolver inbound-endpoint delete -g $RG --dns-resolver-name $RESOLVER -n $IN_EP --yes"
echo "az dns-resolver delete -g $RG -n $RESOLVER --yes"
echo "az group delete -n $RG --yes --no-wait"
