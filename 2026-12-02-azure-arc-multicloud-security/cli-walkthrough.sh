#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Azure Arc Multicloud Security - Read-Only & Safe-by-Default CLI Walkthrough
# ==============================================================================
# Default mode is DRY-RUN (EXECUTE=0). Nothing is executed or created unless
# you explicitly run: EXECUTE=1 ./cli-walkthrough.sh
#
# Cost & Safety Warning:
# Do not create connectors, Arc-enabled servers, Policy assignments, Machine
# Configuration assignments, ESU licenses, or other billable resources unless
# you have reviewed pricing and explicitly opted in.
# ==============================================================================

EXECUTE="${EXECUTE:-0}"
SUBSCRIPTION_ID="${SUBSCRIPTION_ID:-00000000-0000-0000-0000-000000000000}"
RESOURCE_GROUP="${RESOURCE_GROUP:-AWS_123456789012}"

run_cmd() {
  local label="$1"
  shift
  echo ""
  echo "=== ${label} ==="
  echo "+ $*"
  if [[ "${EXECUTE}" == "1" ]]; then
    "$@"
  else
    echo "[DRY-RUN] Skipped (set EXECUTE=1 to run read-only inspection commands)."
  fi
}

echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute read-only inspection commands)"
echo "Target Subscription: ${SUBSCRIPTION_ID}"
echo "Sample Connector Resource Group Pattern: ${RESOURCE_GROUP}"

# 1. Verify Azure CLI and connectedmachine extension (read-only)
run_cmd "1. Check Azure CLI version" \
  az version

run_cmd "2. List installed Azure CLI extensions (look for connectedmachine and resource-graph)" \
  az extension list --output table

# 2. List Arc-enabled servers discovered/onboarded into a connector resource group
run_cmd "3. List Arc-enabled servers in the target resource group" \
  az connectedmachine list \
    --resource-group "${RESOURCE_GROUP}" \
    --subscription "${SUBSCRIPTION_ID}" \
    --output table

# 3. Inspect subscription-scope Azure Policy assignments (where Security Baselines preview assigns audit policies)
run_cmd "4. List subscription-scope Azure Policy assignments" \
  az policy assignment list \
    --scope "/subscriptions/${SUBSCRIPTION_ID}" \
    --output table

# 4. Query Machine Configuration Guest Assignments via Azure Resource Graph (non-compliant machines)
run_cmd "5. Query non-compliant Machine Configuration Guest Assignments (Azure Resource Graph)" \
  az graph query \
    --subscriptions "${SUBSCRIPTION_ID}" \
    -q "guestconfigurationresources | where type =~ 'microsoft.guestconfiguration/guestconfigurationassignments' | project properties.targetResourceId, name, properties.complianceStatus, properties.policyAssignmentId | where properties_complianceStatus =~ 'NonCompliant'"

# 5. Query eligible Arc-enabled Windows Server 2016 machines in AWS_ or GCP_ resource groups
run_cmd "6. Query eligible Windows Server 2016 Arc machines for ESU review (Azure Resource Graph)" \
  az graph query \
    --subscriptions "${SUBSCRIPTION_ID}" \
    -q "resources | where type =~ 'microsoft.hybridcompute/machines' | where resourceGroup startswith 'AWS_' or resourceGroup startswith 'GCP_' | extend osSku = tolower(tostring(properties.osSku)), cores = toint(properties.detectedProperties.coreCount) | where osSku contains '2016' | project name, resourceGroup, osSku, cores, status = tostring(properties.status)"

# 6. Inspect Azure Arc Private Link Scopes in the subscription
run_cmd "7. List Azure Arc Private Link Scopes" \
  az connectedmachine private-link-scope list \
    --subscription "${SUBSCRIPTION_ID}" \
    --output table

echo ""
echo "Walkthrough complete. No billable resources were created."
