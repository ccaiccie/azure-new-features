#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Accelerated Networking.
# Dry-run by default: EXECUTE=0 prints commands without running them.
# To actually execute against your active az login session, run:
#   EXECUTE=1 RG=rg-accelnet-lab NIC=nic-accelnet-lab-01 VM=vm-accelnet-lab-01 ./cli-walkthrough.sh

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
LOCATION="${LOCATION:-eastus2}"
RG="${RG:-rg-accelnet-lab}"
NIC="${NIC:-nic-accelnet-lab-01}"
VM="${VM:-vm-accelnet-lab-01}"
SKU_FAMILY="${SKU_FAMILY:-Standard_D2s_v5}"

run_cmd() {
  echo "+ $*"
  if [ "$EXECUTE" = "1" ]; then
    "$@"
  else
    echo "  [DRY-RUN] Skipped (set EXECUTE=1 to run)"
  fi
}

echo "=== Azure Accelerated Networking CLI Walkthrough (EXECUTE=${EXECUTE}) ==="
echo

echo "--- 1. Check whether a VM SKU supports Accelerated Networking in ${LOCATION} ---"
run_cmd az vm list-skus \
  --location "$LOCATION" \
  --size "$SKU_FAMILY" \
  --query "[].{Name:name, AccelNet:capabilities[?name=='AcceleratedNetworkingEnabled'].value | [0]}" \
  --output table

echo
echo "--- 2. Inspect current Accelerated Networking state on a NIC ---"
run_cmd az network nic show \
  --resource-group "$RG" \
  --name "$NIC" \
  --query "{name:name, acceleratedNetworking:enableAcceleratedNetworking, ipForwarding:enableIPForwarding}" \
  --output table

echo
echo "--- 3. Enable Accelerated Networking on an existing VM (MUST deallocate first) ---"
echo "    Note: If the VM is in an Availability Set or VMSS, ALL VMs in that set must be deallocated first."
run_cmd az vm deallocate \
  --resource-group "$RG" \
  --name "$VM"

run_cmd az network nic update \
  --resource-group "$RG" \
  --name "$NIC" \
  --accelerated-networking true

run_cmd az vm start \
  --resource-group "$RG" \
  --name "$VM"

echo
echo "--- 4. Verify inside a Linux guest OS (run inside the VM over SSH/Bastion) ---"
echo "  lspci | grep -iE 'mellanox|microsoft|ethernet'"
echo "  ethtool -S eth0 | grep -E '^[[:space:]]+vf_'"

echo
echo "--- 5. Verify inside a Windows guest OS (run inside the VM) ---"
echo "  Device Manager -> Network adapters (look for Mellanox ConnectX VF or Microsoft Azure Network Adapter)"
echo "  PowerShell: Get-NetAdapter | Format-Table Name, InterfaceDescription, Status"

echo
echo "=== Done. Reminder: destroy or deallocate any billable test VMs when finished. ==="
