#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Network Watcher IP flow verify.
# Defaults to EXECUTE=0 (dry-run only). Do not target a production subscription.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG_NAME="${RG_NAME:-rg-ipflow-lab}"
VM_NAME="${VM_NAME:-vm-ipflow-lab}"
NIC_NAME="${NIC_NAME:-nic-vm-ipflow-lab}"
LOCAL_IP="${LOCAL_IP:-10.0.0.4}"

# RFC 5737 documentation remote IP for example external tests, plus in-VNet and out-of-VNet private IPs
REMOTE_INTERNET_IP="${REMOTE_INTERNET_IP:-198.51.100.20}"
REMOTE_VNET_IP="${REMOTE_VNET_IP:-10.0.1.10}"
REMOTE_OUTSIDE_PRIV_IP="${REMOTE_OUTSIDE_PRIV_IP:-10.10.10.10}"

run_cmd() {
  echo "+ $*"
  if [ "$EXECUTE" = "1" ]; then
    "$@"
  fi
}

echo "=== Azure Network Watcher IP Flow Verify CLI Walkthrough ==="
echo "Mode: EXECUTE=${EXECUTE} (0 = dry-run print only, 1 = run against active az CLI subscription)"
echo "Target: RG=${RG_NAME}, VM=${VM_NAME}, NIC=${NIC_NAME}, LocalIP=${LOCAL_IP}"
echo

echo "# 1. Verify Network Watcher instances enabled in your subscription"
run_cmd az network watcher list --out table
echo

echo "# 2. Outbound TCP test to external documentation IP on port 80 (expected: Allow via AllowInternetOutBound)"
run_cmd az network watcher test-ip-flow \
  --direction Outbound \
  --protocol TCP \
  --local "${LOCAL_IP}:60000" \
  --remote "${REMOTE_INTERNET_IP}:80" \
  --vm "${VM_NAME}" \
  --nic "${NIC_NAME}" \
  --resource-group "${RG_NAME}" \
  --out table
echo

echo "# 3. Outbound TCP test to in-VNet private IP on port 80 (expected: Allow via AllowVnetOutBound)"
run_cmd az network watcher test-ip-flow \
  --direction Outbound \
  --protocol TCP \
  --local "${LOCAL_IP}:60000" \
  --remote "${REMOTE_VNET_IP}:80" \
  --vm "${VM_NAME}" \
  --nic "${NIC_NAME}" \
  --resource-group "${RG_NAME}" \
  --out table
echo

echo "# 4. Outbound TCP test to private IP outside VNet space (expected: Deny via DenyAllOutBound)"
run_cmd az network watcher test-ip-flow \
  --direction Outbound \
  --protocol TCP \
  --local "${LOCAL_IP}:60000" \
  --remote "${REMOTE_OUTSIDE_PRIV_IP}:80" \
  --vm "${VM_NAME}" \
  --nic "${NIC_NAME}" \
  --resource-group "${RG_NAME}" \
  --out table
echo

echo "# 5. Inbound TCP test from private IP outside VNet space to port 80 (expected: Deny via DenyAllInBound)"
run_cmd az network watcher test-ip-flow \
  --direction Inbound \
  --protocol TCP \
  --local "${LOCAL_IP}:80" \
  --remote "${REMOTE_OUTSIDE_PRIV_IP}:60000" \
  --vm "${VM_NAME}" \
  --nic "${NIC_NAME}" \
  --resource-group "${RG_NAME}" \
  --out table
echo

echo "# 6. Inspect effective NSG security rules applied to the VM network interface"
run_cmd az network nic list-effective-nsg \
  --resource-group "${RG_NAME}" \
  --name "${NIC_NAME}" \
  --out json
echo

if [ "$EXECUTE" = "0" ]; then
  echo "Dry-run complete. No Azure commands were executed."
  echo "To run against a sandbox lab, set EXECUTE=1 and pass RG_NAME, VM_NAME, NIC_NAME, and LOCAL_IP."
fi
