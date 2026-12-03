#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for ExpressRoute Route Filters.
# Defaults to EXECUTE=0 (dry-run only). No commands run against Azure unless EXECUTE=1.
#
# COST AND SAFETY WARNING:
# ExpressRoute circuits are expensive, and attaching/detaching a route filter on an
# active circuit immediately changes BGP prefix advertisements. This script NEVER
# creates an ExpressRoute circuit, Microsoft peering, or public IP prefix.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG_NAME="${RG_NAME:-rg-er-routefilter-lab}"
LOCATION="${LOCATION:-eastus}"
FILTER_NAME="${FILTER_NAME:-rf-mspeering-lab}"
RULE_NAME="${RULE_NAME:-Allow-Selected-Communities}"
COMMUNITY_PRIMARY="${COMMUNITY_PRIMARY:-12076:51004}"
COMMUNITY_EXTRA="${COMMUNITY_EXTRA:-12076:5070}"
CIRCUIT_NAME="${CIRCUIT_NAME:-er-circuit-existing-example}"

run_cmd() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  fi
}

echo "==================================================================="
echo "Azure ExpressRoute Route Filters — CLI Walkthrough"
echo "Mode: $( [[ "${EXECUTE}" == "1" ]] && echo "LIVE EXECUTION (EXECUTE=1)" || echo "DRY-RUN ONLY (EXECUTE=0)" )"
echo "==================================================================="
echo

echo "# Step 1: Verify Azure CLI version (official docs require 2.0.28 or later)"
run_cmd az --version

echo
echo "# Step 2: Query live BGP service communities from Azure (do not rely on memorized lists)"
run_cmd az network route-filter rule list-service-communities --output table

echo
echo "# Step 3: Create the route filter resource (location must match the ExpressRoute circuit)"
run_cmd az network route-filter create \
  --name "${FILTER_NAME}" \
  --resource-group "${RG_NAME}" \
  --location "${LOCATION}"

echo
echo "# Step 4: Create the single Allow rule with selected BGP community values"
run_cmd az network route-filter rule create \
  --filter-name "${FILTER_NAME}" \
  --name "${RULE_NAME}" \
  --communities "${COMMUNITY_PRIMARY}" \
  --access Allow \
  --resource-group "${RG_NAME}"

echo
echo "# Step 5: Inspect route filter properties"
run_cmd az network route-filter show \
  --resource-group "${RG_NAME}" \
  --name "${FILTER_NAME}"

echo
echo "# Step 6: Attach the route filter to an EXISTING provisioned circuit's Microsoft peering"
echo "# (Requires an active provisioned circuit with Microsoft peering already configured)"
run_cmd az network express-route peering update \
  --circuit-name "${CIRCUIT_NAME}" \
  --resource-group "${RG_NAME}" \
  --name MicrosoftPeering \
  --route-filter "${FILTER_NAME}"

echo
echo "# Step 7: Update BGP community list on an attached route filter"
echo "# (Official docs: updates automatically propagate prefix advertisement changes over BGP)"
run_cmd az network route-filter rule update \
  --filter-name "${FILTER_NAME}" \
  --name "${RULE_NAME}" \
  --resource-group "${RG_NAME}" \
  --add communities "${COMMUNITY_EXTRA}"

echo
echo "# Step 8: Detach the route filter from Microsoft peering"
echo "# (Official docs: once detached, no prefixes are advertised through the BGP session)"
run_cmd az network express-route peering update \
  --circuit-name "${CIRCUIT_NAME}" \
  --resource-group "${RG_NAME}" \
  --name MicrosoftPeering \
  --remove routeFilter

echo
echo "# Step 9: Clean up (you can only delete a route filter after detaching it from all circuits)"
run_cmd az network route-filter delete \
  --name "${FILTER_NAME}" \
  --resource-group "${RG_NAME}"

echo
if [[ "${EXECUTE}" != "1" ]]; then
  echo "Dry-run complete. Zero Azure resources were created or modified."
fi
