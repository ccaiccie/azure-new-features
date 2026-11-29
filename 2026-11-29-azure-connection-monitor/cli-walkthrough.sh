#!/usr/bin/env bash
# Azure CLI walkthrough for Network Watcher Connection Monitor
# Review variables and run each section deliberately in your own lab subscription.
set -euo pipefail

LOCATION="eastus"
RG="rg-connmon-lab"
CM_NAME="cm-lab-tcp443"
VM_NAME="vm-connmon-src"
LAW_NAME="law-connmon-lab"

# 1. Inspect the source VM resource ID and Log Analytics workspace ID
VM_ID=$(az vm show --resource-group "$RG" --name "$VM_NAME" --query id -o tsv)
LAW_ID=$(az monitor log-analytics workspace show --resource-group "$RG" --workspace-name "$LAW_NAME" --query id -o tsv)

# 2. Create a Connection Monitor (v2) with TCP 443 test configuration and thresholds
az network watcher connection-monitor create \
  --location "$LOCATION" \
  --name "$CM_NAME" \
  --endpoint-source-name "src-vm-eastus" \
  --endpoint-source-resource-id "$VM_ID" \
  --endpoint-dest-name "dst-mslearn" \
  --endpoint-dest-address "learn.microsoft.com" \
  --test-group-name "tg-vm-to-mslearn" \
  --test-config-name "tc-tcp-443" \
  --protocol Tcp \
  --tcp-port 443 \
  --test-frequency 60 \
  --threshold-failed-percent 10 \
  --threshold-round-trip-time 50 \
  --output-type Workspace \
  --workspace-ids "$LAW_ID"

# 3. Verify the Connection Monitor and list test groups
az network watcher connection-monitor show \
  --location "$LOCATION" \
  --name "$CM_NAME" \
  -o table

# 4. Simulate a failure by adding an outbound NSG deny rule on port 443 (optional test)
# az network nsg rule create \
#   --resource-group "$RG" \
#   --nsg-name "nsg-connmon-source" \
#   --name "Deny-Outbound-HTTPS-Test" \
#   --priority 90 \
#   --direction Outbound \
#   --access Deny \
#   --protocol Tcp \
#   --destination-port-ranges 443

# 5. Query Log Analytics for recent test results and path issues (replace <WORKSPACE_GUID>)
# az monitor log-analytics query \
#   --workspace "<WORKSPACE_GUID>" \
#   --analytics-query "NWConnectionMonitorTestResult | where TimeGenerated > ago(30m) | project TimeGenerated, TestGroupName, SourceName, DestinationName, TestResult, ChecksFailedPercent, AvgRoundTripTimeMs | order by TimeGenerated desc" \
#   -o table
#
# az monitor log-analytics query \
#   --workspace "<WORKSPACE_GUID>" \
#   --analytics-query "NWConnectionMonitorPathResult | where TimeGenerated > ago(30m) | where isnotempty(Issues) | project TimeGenerated, SourceName, DestinationName, Hops, Issues | order by TimeGenerated desc" \
#   -o table

# 6. Teardown: delete the Connection Monitor and resource group so nothing stays running
# az network watcher connection-monitor delete --location "$LOCATION" --name "$CM_NAME"
# az group delete --name "$RG" --yes --no-wait
