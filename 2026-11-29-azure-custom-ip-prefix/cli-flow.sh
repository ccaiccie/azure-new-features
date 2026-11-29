#!/usr/bin/env bash
# Safe-by-default Azure CLI reference flow for Azure Custom IP Address Prefix (BYOIP).
# DRY_RUN defaults to true so running this script prints the official command sequence
# without executing against any live subscription or customer IP range.

set -euo pipefail

DRY_RUN="${DRY_RUN:-true}"
RG="rg-byoip-lab-westus2"
LOC="westus2"
CIP_NAME="cip-unified-lab-01"
PIPFX_NAME="pipfx-derived-lab-01"
CIDR="203.0.113.0/24"          # RFC 5737 documentation placeholder
ROA_EXPIRY="20271231"
SUB_ID="00000000-0000-0000-0000-000000000000"
AUTH_MSG="${SUB_ID}|${CIDR}|${ROA_EXPIRY}"
SIGNED_MSG="<BASE64_SHA256_SIGNED_MESSAGE>"

run_cmd() {
  echo "+ $*"
  if [ "$DRY_RUN" != "true" ]; then
    eval "$@"
  fi
}

echo "=== Azure Custom IP Prefix (BYOIP) Official CLI Lifecycle (DRY_RUN=${DRY_RUN}) ==="

echo ""
echo "# 1. Provision a unified Custom IPv4 Prefix (zone-redundant in an AZ region)"
run_cmd "az network custom-ip prefix create --name ${CIP_NAME} --resource-group ${RG} --location ${LOC} --cidr '${CIDR}' --zone 1 2 3 --authorization-message '${AUTH_MSG}' --signed-message '${SIGNED_MSG}'"

echo ""
echo "# 2. Check provisioning status (Provisioning -> Provisioned, ~30 min estimate)"
run_cmd "az network custom-ip prefix show --name ${CIP_NAME} --resource-group ${RG}"
run_cmd "az network custom-ip prefix list --resource-group ${RG}"

echo ""
echo "# 3. Derive a Standard SKU Public IP Prefix while in Provisioned / Commissioning / Commissioned state"
run_cmd "az network public-ip prefix create --name ${PIPFX_NAME} --resource-group ${RG} --location ${LOC} --length 28 --zone 1 2 3 --custom-ip-prefix-name ${CIP_NAME}"

echo ""
echo "# 4. Commission the Custom IP Prefix to begin advertisement (~3-4 hours estimate for global/unified)"
run_cmd "az network custom-ip prefix update --name ${CIP_NAME} --resource-group ${RG} --state commission"

echo ""
echo "# 5. Safe reverse-order teardown (do NOT remove RIR ROA until decommission finishes!)"
echo "# 5a. Delete all derived Public IP addresses and Public IP prefixes first"
run_cmd "az network public-ip prefix delete --name ${PIPFX_NAME} --resource-group ${RG}"

echo "# 5b. Decommission the Custom IP Prefix (~3-4 hours estimate; CommissionedState -> Provisioned)"
run_cmd "az network custom-ip prefix update --name ${CIP_NAME} --resource-group ${RG} --state decommission"

echo "# 5c. Deprovision the Custom IP Prefix (~30-60 minutes estimate; CommissionedState -> Deprovisioned)"
run_cmd "az network custom-ip prefix update --name ${CIP_NAME} --resource-group ${RG} --state deprovision"

echo "# 5d. Delete the Custom IP Prefix resource once in Deprovisioned (or ValidationFailed) state"
run_cmd "az network custom-ip prefix delete --name ${CIP_NAME} --resource-group ${RG}"
