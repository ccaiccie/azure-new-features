#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Firewall IP Groups.
# Policy and IP Group objects only (NO Azure Firewall deployment).
#
# By default, EXECUTE=0 prints every command as a dry run without calling Azure.
# To execute against your own logged-in subscription, opt in explicitly:
#   EXECUTE=1 bash cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-azfw-ipgroups-lab}"
LOC="${LOC:-eastus}"
POLICY="${POLICY:-afwp-ipgroups-lab}"
RCG="${RCG:-rcg-ipgroups-demo}"
SUB_PLACEHOLDER="00000000-0000-0000-0000-000000000000"

run_cmd() {
  if [ "$EXECUTE" = "1" ]; then
    echo "[EXEC] $*"
    "$@"
  else
    echo "[DRY-RUN] $*"
  fi
}

echo "=== Azure Firewall IP Groups CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Policy-only lab: no Azure Firewall resource is created."
echo ""

# 1. Create resource group
run_cmd az group create \
  --name "$RG" \
  --location "$LOC"

# 2. Create IP Groups with RFC 5737 documentation prefixes
run_cmd az network ip-group create \
  --name "ipg-branch-offices-lab" \
  --resource-group "$RG" \
  --location "$LOC" \
  --ip-addresses "192.0.2.0/26" "192.0.2.64/26" "192.0.2.128-192.0.2.143"

run_cmd az network ip-group create \
  --name "ipg-shared-services-lab" \
  --resource-group "$RG" \
  --location "$LOC" \
  --ip-addresses "198.51.100.10" "198.51.100.64/26"

# 3. Inspect an IP Group (shows addresses, firewalls, and firewallPolicies)
run_cmd az network ip-group show \
  --name "ipg-branch-offices-lab" \
  --resource-group "$RG"

# 4. Create an Azure Firewall Policy (policy object only; no firewall deployed)
run_cmd az network firewall policy create \
  --name "$POLICY" \
  --resource-group "$RG" \
  --location "$LOC"

# 5. Create a Rule Collection Group inside the policy
run_cmd az network firewall policy rule-collection-group create \
  --name "$RCG" \
  --policy-name "$POLICY" \
  --resource-group "$RG" \
  --priority 500

# 6. Add a Network Rule Collection referencing the two IP Groups
BRANCH_IPG_ID="/subscriptions/${SUB_PLACEHOLDER}/resourceGroups/${RG}/providers/Microsoft.Network/ipGroups/ipg-branch-offices-lab"
SHARED_IPG_ID="/subscriptions/${SUB_PLACEHOLDER}/resourceGroups/${RG}/providers/Microsoft.Network/ipGroups/ipg-shared-services-lab"

run_cmd az network firewall policy rule-collection-group collection add-filter-collection \
  --name "net-branch-to-shared" \
  --policy-name "$POLICY" \
  --resource-group "$RG" \
  --rule-collection-group-name "$RCG" \
  --collection-priority 400 \
  --action Allow \
  --rule-name "allow-branch-https-to-shared" \
  --rule-type NetworkRule \
  --ip-protocols TCP \
  --source-ip-groups "$BRANCH_IPG_ID" \
  --destination-ip-groups "$SHARED_IPG_ID" \
  --destination-ports 443

# 7. Update one IP Group to add a new branch prefix (automatically applies to all referencing rules)
run_cmd az network ip-group update \
  --name "ipg-branch-offices-lab" \
  --resource-group "$RG" \
  --ip-addresses "192.0.2.0/26" "192.0.2.64/26" "192.0.2.128-192.0.2.143" "192.0.2.192/26"

# 8. Cleanup order: dissociate/delete policy before deleting IP Groups
run_cmd az network firewall policy delete \
  --name "$POLICY" \
  --resource-group "$RG"

run_cmd az network ip-group delete \
  --name "ipg-branch-offices-lab" \
  --resource-group "$RG" \
  --yes

run_cmd az network ip-group delete \
  --name "ipg-shared-services-lab" \
  --resource-group "$RG" \
  --yes

echo ""
echo "Done. Set EXECUTE=1 only if you intend to run these commands in your own Azure subscription."
