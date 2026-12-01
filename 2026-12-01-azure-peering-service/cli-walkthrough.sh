#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Peering Service.
# Defaults to EXECUTE=0 (dry-run only: prints commands without executing them).
#
# WARNING: Do NOT attach this lab to a production partner circuit or advertise
# real production IPv4 prefixes. Only run with EXECUTE=1 in a non-production
# subscription after confirming your partner details.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"

RG="${RG:-rg-peering-service-lab}"
LOCATION="${LOCATION:-eastus}"
PS_NAME="${PS_NAME:-ps-branch-lab-01}"
PS_COUNTRY="${PS_COUNTRY:-united states}"
PS_LOCATION="${PS_LOCATION:-Virginia}"
PS_PROVIDER="${PS_PROVIDER:-REPLACE_WITH_PARTNER_NAME}"
PREFIX_NAME="${PREFIX_NAME:-prefix-branch-01}"
PREFIX_CIDR="${PREFIX_CIDR:-203.0.113.0/24}"
PREFIX_KEY="${PREFIX_KEY:-00000000-0000-0000-0000-000000000000}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Peering Service CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Tip: Export EXECUTE=1 only when you intentionally opt in."
echo

echo "--- Step 1: Register feature flag and Microsoft.Peering provider ---"
run_cmd az feature register --namespace Microsoft.Peering --name AllowPeeringService
run_cmd az provider register --name Microsoft.Peering
echo

echo "--- Step 2: Discover supported countries, metro locations, and partners ---"
run_cmd az peering service country list --output table
run_cmd az peering service location list --country "${PS_COUNTRY}" --output table
run_cmd az peering service provider list --output table
echo

echo "--- Step 3: Create resource group and Peering Service connection ---"
run_cmd az group create --name "${RG}" --location "${LOCATION}"
run_cmd az peering service create \
  --location "${LOCATION}" \
  --peering-service-name "${PS_NAME}" \
  --resource-group "${RG}" \
  --peering-service-location "${PS_LOCATION}" \
  --peering-service-provider "${PS_PROVIDER}"
echo

echo "--- Step 4: Register a Peering Service prefix with partner-issued prefix key ---"
run_cmd az peering service prefix create \
  --peering-service-name "${PS_NAME}" \
  --prefix-name "${PREFIX_NAME}" \
  --resource-group "${RG}" \
  --peering-service-prefix-key "${PREFIX_KEY}" \
  --prefix "${PREFIX_CIDR}"
echo

echo "--- Step 5: Inspect connections and prefixes ---"
run_cmd az peering service list --resource-group "${RG}" --output table
run_cmd az peering service prefix list --peering-service-name "${PS_NAME}" --resource-group "${RG}" --output table
echo

echo "--- Step 6: Cleanup (remove prefix, connection, and lab resource group) ---"
run_cmd az peering service prefix delete \
  --peering-service-name "${PS_NAME}" \
  --prefix-name "${PREFIX_NAME}" \
  --resource-group "${RG}"
run_cmd az peering service delete \
  --peering-service-name "${PS_NAME}" \
  --resource-group "${RG}"
run_cmd az group delete --name "${RG}" --yes --no-wait
