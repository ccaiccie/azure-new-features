#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure Network Watcher Next Hop.
# Defaults to EXECUTE=0 (dry-run): prints documented commands without executing them.
# To run against an existing lab you explicitly deployed, set EXECUTE=1.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
RG="${RG:-rg-nw-nexthop-lab}"
LOCATION="${LOCATION:-eastus}"
VM_NAME="${VM_NAME:-myVM}"
SOURCE_IP="${SOURCE_IP:-10.0.0.4}"

# Documented tutorial destinations:
# 1) Public IP (www.bing.com from the official Microsoft Learn tutorial) -> Internet (System Route) or VirtualAppliance (UDR)
# 2) Same-VNet IP (myNVA) -> VirtualNetwork (System Route)
# 3) Private IP outside VNet (10.1.0.5) -> None (dropped by default 10.0.0.0/8 system route)
DEST_PUBLIC="${DEST_PUBLIC:-13.107.21.200}"
DEST_LOCAL="${DEST_LOCAL:-10.0.0.5}"
DEST_UNROUTED="${DEST_UNROUTED:-10.1.0.5}"

run_cmd() {
  echo ""
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    "$@"
  else
    echo "  [DRY-RUN: EXECUTE=0, command not executed]"
  fi
}

echo "================================================================="
echo "Azure Network Watcher Next Hop - CLI Walkthrough (EXECUTE=$EXECUTE)"
echo "================================================================="

echo ""
echo "# 1. Verify Network Watcher is enabled in the VM's region"
run_cmd az network watcher list -o table

echo ""
echo "# 2. (Optional) Enable Network Watcher if previously opted out"
run_cmd az network watcher configure -g NetworkWatcherRG -l "$LOCATION" --enabled true

echo ""
echo "# 3. Check Next Hop to a public destination ($DEST_PUBLIC)"
echo "#    Baseline expects: nextHopType=Internet, routeTableId=System Route"
echo "#    With 0.0.0.0/0 UDR: nextHopType=VirtualAppliance, nextHopIpAddress=10.0.0.5, routeTableId=<UDR ID>"
run_cmd az network watcher show-next-hop \
  -g "$RG" \
  --vm "$VM_NAME" \
  --source-ip "$SOURCE_IP" \
  --dest-ip "$DEST_PUBLIC" \
  -o json

echo ""
echo "# 4. Check Next Hop to another VM in the same VNet ($DEST_LOCAL)"
echo "#    Expects: nextHopType=VirtualNetwork, routeTableId=System Route"
run_cmd az network watcher show-next-hop \
  -g "$RG" \
  --vm "$VM_NAME" \
  --source-ip "$SOURCE_IP" \
  --dest-ip "$DEST_LOCAL" \
  -o json

echo ""
echo "# 5. Check Next Hop to a private IP outside the VNet address space ($DEST_UNROUTED)"
echo "#    Expects: nextHopType=None (traffic dropped by default 10.0.0.0/8 system route)"
run_cmd az network watcher show-next-hop \
  -g "$RG" \
  --vm "$VM_NAME" \
  --source-ip "$SOURCE_IP" \
  --dest-ip "$DEST_UNROUTED" \
  -o json

echo ""
echo "# 6. Inspect effective routes on the VM's NIC to confirm longest prefix match"
run_cmd az network nic show-effective-route-table \
  -g "$RG" \
  -n nic-myvm \
  -o table

echo ""
echo "Done. Set EXECUTE=1 only after opting into lab resources, and run 'terraform destroy' when finished."
