#!/usr/bin/env bash
# ==============================================================================
# Azure Firewall Structured Logs — Safe Azure CLI Walkthrough
# ==============================================================================
# SAFE BY DEFAULT:
#   DRY_RUN defaults to "true", so running this script prints the exact official
#   Azure CLI commands without creating or modifying any Azure resources.
#
# COST WARNING:
#   Running with DRY_RUN=false against a real subscription can incur Azure
#   Monitor Logs, Storage, Event Hubs, and Azure Firewall charges.
#   Check official pricing pages before enabling logging:
#     https://azure.microsoft.com/pricing/details/azure-firewall/
#     https://azure.microsoft.com/pricing/details/monitor/
# ==============================================================================

set -euo pipefail

DRY_RUN="${DRY_RUN:-true}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-azfw-slog-lab}"
FIREWALL_NAME="${FIREWALL_NAME:-azfw-slog-lab-azfw}"
WORKSPACE_NAME="${WORKSPACE_NAME:-azfw-slog-lab-law}"
DIAG_NAME="${DIAG_NAME:-azfw-resource-specific-diag}"

# Placeholder IDs when in dry-run mode; set real IDs in your shell if opting in.
FIREWALL_ID="${FIREWALL_ID:-/subscriptions/<subscription-id>/resourceGroups/${RESOURCE_GROUP}/providers/Microsoft.Network/azureFirewalls/${FIREWALL_NAME}}"
WORKSPACE_ID="${WORKSPACE_ID:-/subscriptions/<subscription-id>/resourceGroups/${RESOURCE_GROUP}/providers/Microsoft.OperationalInsights/workspaces/${WORKSPACE_NAME}}"

run_cmd() {
  echo "+ $*"
  if [[ "${DRY_RUN}" != "true" ]]; then
    "$@"
  fi
}

echo "=== Mode: DRY_RUN=${DRY_RUN} ==="
echo ""

echo "1) List supported diagnostic log categories for an Azure Firewall:"
run_cmd az monitor diagnostic-settings categories list \
  --resource "${FIREWALL_ID}" \
  --output table

echo ""
echo "2) Create a diagnostic setting using Resource-Specific tables (--export-to-resource-specific true):"
run_cmd az monitor diagnostic-settings create \
  --name "${DIAG_NAME}" \
  --resource "${FIREWALL_ID}" \
  --workspace "${WORKSPACE_ID}" \
  --export-to-resource-specific true \
  --logs '[
    {"category": "AZFWNetworkRule", "enabled": true},
    {"category": "AZFWNatRule", "enabled": true},
    {"category": "AZFWApplicationRule", "enabled": true},
    {"category": "AZFWThreatIntel", "enabled": true},
    {"category": "AZFWDnsQuery", "enabled": true},
    {"category": "AZFWFqdnResolveFailure", "enabled": true}
  ]' \
  --metrics '[{"category": "AllMetrics", "enabled": true}]'

echo ""
echo "3) Verify the diagnostic setting:"
run_cmd az monitor diagnostic-settings show \
  --name "${DIAG_NAME}" \
  --resource "${FIREWALL_ID}" \
  --output jsonc

echo ""
echo "4) Optional: Switch a resource-specific table to the Basic plan (up to 80% cost reduction)."
echo "   NOTE: Policy Analytics and Security Copilot are NOT compatible with Basic."
echo "   NOTE: A table plan can only be updated once every 7 days."
run_cmd az monitor log-analytics workspace table update \
  --resource-group "${RESOURCE_GROUP}" \
  --workspace-name "${WORKSPACE_NAME}" \
  --name "AZFWNetworkRule" \
  --plan Basic

echo ""
echo "5) Sample KQL query against AZFWNetworkRule:"
cat <<'KQL'
AZFWNetworkRule
| where TimeGenerated > ago(1h)
| where Action == "Deny"
| project TimeGenerated, Action, ActionReason, SourceIp, SourcePort,
          DestinationIp, DestinationPort, Protocol,
          Policy, RuleCollectionGroup, RuleCollection, Rule
| order by TimeGenerated desc
| take 50
KQL

echo ""
echo "6) Cleanup command (when finished testing):"
run_cmd az monitor diagnostic-settings delete \
  --name "${DIAG_NAME}" \
  --resource "${FIREWALL_ID}"
