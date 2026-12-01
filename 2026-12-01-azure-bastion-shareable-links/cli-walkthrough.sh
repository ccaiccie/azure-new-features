#!/usr/bin/env bash
set -euo pipefail

# Azure Bastion Shareable Links — Safe-by-Default CLI Walkthrough
# Defaults to dry-run mode (EXECUTE=0). Set EXECUTE=1 ONLY in an isolated sandbox subscription.
# WARNING: Never run this against a production Bastion host or a production virtual machine.

EXECUTE="${EXECUTE:-0}"
RG="${RG:-bastion-sl-lab-rg}"
BASTION_NAME="${BASTION_NAME:-bastion-sl-lab-bastion}"
VM_NAME="${VM_NAME:-bastion-sl-lab-vm}"
SUBSCRIPTION_ID="${SUBSCRIPTION_ID:-<YOUR-SANDBOX-SUBSCRIPTION-ID>}"
API_VERSION="2024-05-01"

run_cmd() {
  echo ""
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    eval "$@"
  else
    echo "  [DRY-RUN] Skipped because EXECUTE=0"
  fi
}

echo "=== Azure Bastion Shareable Links CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run, 1 = execute)"
echo "Resource Group: ${RG} | Bastion: ${BASTION_NAME} | Target VM: ${VM_NAME}"

# 1. Inspect current Bastion SKU and shareable-link flag
run_cmd "az network bastion show \
  --resource-group \"${RG}\" \
  --name \"${BASTION_NAME}\" \
  --query \"{name:name, sku:sku.name, shareableLink:enableShareableLink, provisioningState:provisioningState}\" \
  --output table"

# 2. Enable the Shareable Link feature on a Standard (or Premium) Bastion host
# Per official docs, updating Bastion host settings takes about 10 minutes.
run_cmd "az network bastion update \
  --resource-group \"${RG}\" \
  --name \"${BASTION_NAME}\" \
  --sku Standard \
  --shareable-link true"

# 3. Create a shareable link via the documented Microsoft.Network/bastionHosts/createShareableLinks/action endpoint
VM_RESOURCE_ID="/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RG}/providers/Microsoft.Compute/virtualMachines/${VM_NAME}"
BASTION_BASE_URI="https://management.azure.com/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RG}/providers/Microsoft.Network/bastionHosts/${BASTION_NAME}"

run_cmd "az rest --method post \
  --uri \"${BASTION_BASE_URI}/createShareableLinks?api-version=${API_VERSION}\" \
  --body '{\"vms\":[{\"vm\":{\"id\":\"${VM_RESOURCE_ID}\"}}]}'"

# 4. List active shareable links (requires Microsoft.Network/bastionHosts/getShareableLinks/action)
run_cmd "az rest --method post \
  --uri \"${BASTION_BASE_URI}/getShareableLinks?api-version=${API_VERSION}\""

# 5. Revoke / delete shareable links for the lab VM immediately after testing
# (requires Microsoft.Network/bastionHosts/deleteShareableLinks/action)
run_cmd "az rest --method post \
  --uri \"${BASTION_BASE_URI}/deleteShareableLinks?api-version=${API_VERSION}\" \
  --body '{\"vms\":[{\"vm\":{\"id\":\"${VM_RESOURCE_ID}\"}}]}'"

# 6. Disable shareable links on the lab Bastion host if keeping the host
run_cmd "az network bastion update \
  --resource-group \"${RG}\" \
  --name \"${BASTION_NAME}\" \
  --shareable-link false"

# 7. Clean up the entire isolated lab resource group to stop hourly Bastion billing
run_cmd "az group delete --name \"${RG}\" --yes --no-wait"

echo ""
echo "Walkthrough complete. Remember: never email unrevoked shareable links, and destroy lab resources promptly."
