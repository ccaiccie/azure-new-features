#!/usr/bin/env bash
set -euo pipefail

# Safe-by-default Azure CLI walkthrough for Azure Bastion Native Client connections.
# Dry-run by default: EXECUTE=0 prints the documented commands without running them.
# WARNING: Azure Bastion hourly pricing starts from the moment Bastion is deployed,
# regardless of outbound data usage, per the official Microsoft Learn documentation.
# Note: Connecting using a native client is NOT supported on Azure Cloud Shell.

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-bastion-native-client-lab}"
BASTION_NAME="${BASTION_NAME:-bas-native-client-lab}"
TARGET_VM_ID="${TARGET_VM_ID:-/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-bastion-native-client-lab/providers/Microsoft.Compute/virtualMachines/vm-sample-01}"
TARGET_IP="${TARGET_IP:-10.42.2.10}"
SSH_USER="${SSH_USER:-azureuser}"
SSH_KEY_PATH="${SSH_KEY_PATH:-./id_ed25519}"
LOCAL_PORT="${LOCAL_PORT:-50022}"
TARGET_PORT="${TARGET_PORT:-22}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  fi
}

echo "=== Azure Bastion Native Client CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo "Reminder: Native client connections require Azure CLI (2.62.0+ for bastion extension) on a local machine, not Cloud Shell."
echo ""

echo "# 1. Inspect an existing Bastion host (SKU must be Standard or Premium)"
run_cmd az network bastion show \
  --name "$BASTION_NAME" \
  --resource-group "$RG" \
  --query "{name:name, sku:sku.name, tunneling:enableTunneling, ipConnect:enableIpConnect}"

echo ""
echo "# 2. Enable Native Client Support (--enable-tunneling) on an existing Standard/Premium Bastion"
run_cmd az network bastion update \
  --name "$BASTION_NAME" \
  --resource-group "$RG" \
  --enable-tunneling true

echo ""
echo "# 3. Connect to a Windows VM with local RDP client (Windows client -> Windows VM)"
run_cmd az network bastion rdp \
  --name "$BASTION_NAME" \
  --resource-group "$RG" \
  --target-resource-id "$TARGET_VM_ID"

echo ""
echo "# 4. Connect to a Linux VM via SSH using a local private key file (Key Vault SSH keys are not supported)"
run_cmd az network bastion ssh \
  --name "$BASTION_NAME" \
  --resource-group "$RG" \
  --target-resource-id "$TARGET_VM_ID" \
  --auth-type ssh-key \
  --username "$SSH_USER" \
  --ssh-key "$SSH_KEY_PATH"

echo ""
echo "# 5. Connect to a Linux VM via SSH using Microsoft Entra ID (--auth-type AAD)"
run_cmd az network bastion ssh \
  --name "$BASTION_NAME" \
  --resource-group "$RG" \
  --target-resource-id "$TARGET_VM_ID" \
  --auth-type AAD

echo ""
echo "# 6. Open a local TCP tunnel for SSH, SCP/SFTP, or third-party clients like PuTTY"
run_cmd az network bastion tunnel \
  --name "$BASTION_NAME" \
  --resource-group "$RG" \
  --target-resource-id "$TARGET_VM_ID" \
  --resource-port "$TARGET_PORT" \
  --port "$LOCAL_PORT"

echo ""
echo "# 7. Optional IP-based targeting (requires Standard+ SKU and IP-based connection enabled; no UDR on AzureBastionSubnet, no force tunneling)"
run_cmd az network bastion ssh \
  --name "$BASTION_NAME" \
  --resource-group "$RG" \
  --target-ip-address "$TARGET_IP" \
  --auth-type AAD

echo ""
echo "Done. Set EXECUTE=1 only after replacing placeholder values and verifying your target Bastion host."
