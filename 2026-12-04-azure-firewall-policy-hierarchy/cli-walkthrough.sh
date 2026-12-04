#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Firewall Policy Hierarchy.
# Defaults to DRY RUN (EXECUTE=0): prints the exact commands without touching Azure.
# To actually run against your own signed-in Azure subscription:
#   EXECUTE=1 bash cli-walkthrough.sh
#
# Official references:
#   https://learn.microsoft.com/en-us/cli/azure/network/firewall/policy?view=azure-cli-latest
#   https://learn.microsoft.com/en-us/azure/firewall-manager/policy-overview
#   https://learn.microsoft.com/en-us/azure/firewall-manager/rule-hierarchy

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-azfw-policy-hierarchy-lab}"
LOCATION="${LOCATION:-eastus}"
PARENT_POLICY="${PARENT_POLICY:-afwp-base-security-eastus}"
CHILD_POLICY="${CHILD_POLICY:-afwp-child-salesapp-eastus}"
PARENT_RCG="${PARENT_RCG:-rcg-base-security-guardrails}"
CHILD_RCG="${CHILD_RCG:-rcg-child-salesapp-rules}"

run_cmd() {
  if [[ "$EXECUTE" == "1" ]]; then
    echo "+ $*"
    "$@"
  else
    echo "[DRY-RUN EXECUTE=0] $*"
  fi
}

echo "=== Azure Firewall Policy Hierarchy CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Note: Parent and child policies MUST reside in the same region (${LOCATION})."
echo "Note: No billable Azure Firewall instance is created by this script."
echo

# 1. Create resource group
run_cmd az group create \
  --name "$RG" \
  --location "$LOCATION"

# 2. Create parent (base) firewall policy with Threat Intelligence Alert mode + allowlist IP
run_cmd az network firewall policy create \
  --name "$PARENT_POLICY" \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --sku Standard \
  --threat-intel-mode Alert \
  --ip-addresses 192.0.2.10

# 3. Create parent rule collection group and add an org-mandated deny network collection
run_cmd az network firewall policy rule-collection-group create \
  --name "$PARENT_RCG" \
  --policy-name "$PARENT_POLICY" \
  --resource-group "$RG" \
  --priority 200

run_cmd az network firewall policy rule-collection-group collection add-filter-collection \
  --name nrc-org-deny-icmp \
  --policy-name "$PARENT_POLICY" \
  --resource-group "$RG" \
  --rcg-name "$PARENT_RCG" \
  --collection-priority 210 \
  --action Deny \
  --rule-type NetworkRule \
  --rule-name deny-icmp-everywhere \
  --ip-protocols ICMP \
  --source-addresses '*' \
  --destination-addresses '*' \
  --destination-ports '*'

# 4. Create child firewall policy in the SAME region inheriting the parent via --base-policy
#    Overrides Threat Intelligence to a stricter mode (Deny = Alert and deny) and appends an IP.
run_cmd az network firewall policy create \
  --name "$CHILD_POLICY" \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --sku Standard \
  --base-policy "$PARENT_POLICY" \
  --threat-intel-mode Deny \
  --ip-addresses 198.51.100.20

# 5. Create child rule collection group, child-only DNAT collection (NAT is never inherited),
#    and child network + application collections
run_cmd az network firewall policy rule-collection-group create \
  --name "$CHILD_RCG" \
  --policy-name "$CHILD_POLICY" \
  --resource-group "$RG" \
  --priority 500

run_cmd az network firewall policy rule-collection-group collection add-nat-collection \
  --name dnat-salesapp-inbound-web \
  --policy-name "$CHILD_POLICY" \
  --resource-group "$RG" \
  --rcg-name "$CHILD_RCG" \
  --collection-priority 110 \
  --action DNAT \
  --rule-name dnat-https-to-sales-frontend \
  --ip-protocols TCP \
  --source-addresses 198.51.100.0/24 \
  --destination-addresses 203.0.113.10 \
  --destination-ports 443 \
  --translated-address 192.0.2.50 \
  --translated-port 8443

run_cmd az network firewall policy rule-collection-group collection add-filter-collection \
  --name nrc-salesapp-allow-https \
  --policy-name "$CHILD_POLICY" \
  --resource-group "$RG" \
  --rcg-name "$CHILD_RCG" \
  --collection-priority 220 \
  --action Allow \
  --rule-type NetworkRule \
  --rule-name allow-sales-api-egress \
  --ip-protocols TCP \
  --source-addresses 192.0.2.0/24 \
  --destination-addresses 203.0.113.0/24 \
  --destination-ports 443

# 6. Inspect the child policy to confirm basePolicy, threatIntelMode, and allowlist
run_cmd az network firewall policy show \
  --name "$CHILD_POLICY" \
  --resource-group "$RG" \
  --output jsonc

# 7. Cleanup (delete child before parent, or delete the entire lab resource group)
echo
echo "=== Cleanup commands (run when finished) ==="
echo "  az network firewall policy delete --name ${CHILD_POLICY} --resource-group ${RG}"
echo "  az network firewall policy delete --name ${PARENT_POLICY} --resource-group ${RG}"
echo "  az group delete --name ${RG} --yes --no-wait"
echo
echo "=== Optional PowerShell custom role reference (from official rule-hierarchy doc) ==="
echo '  # Actions: "*/read", "Microsoft.Network/*/read", "Microsoft.Network/firewallPolicies/ruleCollectionGroups/write"'
echo '  # New-AzRoleDefinition -InputFile "./RuleCollectionGroupRole.json"'
