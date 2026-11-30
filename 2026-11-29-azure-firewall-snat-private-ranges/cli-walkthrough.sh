#!/usr/bin/env bash
# Safe-by-default Azure CLI & PowerShell reference walkthrough for
# Azure Firewall SNAT private IP address ranges.
#
# By default, EXECUTE=false so this script ONLY prints commands and runs nothing.
# Set EXECUTE=true and supply your own RG, POLICY, and FIREWALL values only when
# you explicitly want to run read-only inspection commands against an existing lab.

set -euo pipefail

EXECUTE="${EXECUTE:-false}"
RG="${RG:-rg-azfw-snat-lab}"
POLICY="${POLICY:-afwp-snat-private-ranges-lab}"
FIREWALL="${FIREWALL:-afw-snat-lab}"

run_or_echo() {
  echo "+ $*"
  if [[ "${EXECUTE}" == "true" ]]; then
    "$@"
  fi
}

echo "=== 1. Official Tooling Reminder (Policy vs. Classic Rules) ==="
echo "Per Microsoft Learn (snat-private-range):"
echo " - Azure Portal and ARM templates support BOTH Firewall Policy and Classic rules."
echo " - PowerShell and Azure CLI snat-private-range docs cover Classic rules on the firewall."
echo " - When a firewall is associated with a Firewall Policy, ALWAYS set SNAT on the Policy."
echo "   The firewall PrivateRange / AdditionalProperties setting is ignored on policy-backed firewalls."
echo ""

echo "=== 2. Read-Only Policy SNAT Inspection (Azure CLI) ==="
run_or_echo az network firewall policy show \
  --resource-group "${RG}" \
  --name "${POLICY}" \
  --query "{name:name, privateRanges:snat.privateRanges, autoLearnPrivateRanges:snat.autoLearnPrivateRanges}" \
  --output table

echo ""
echo "=== 3. Classic-Rules-Only Example (DO NOT use on policy-associated firewalls) ==="
echo "# Keep IANA RFC 1918 defaults + add an internal registered prefix (RFC 5737 sample):"
echo "# az network firewall update -g ${RG} -n ${FIREWALL} --private-ranges IANAPrivateRanges 198.51.100.0/24"
echo "#"
echo "# Official special values (classic firewall only; for Policy, use Terraform/ARM/Portal):"
echo "# Never SNAT network rules (firewall cannot route directly to the Internet):"
echo "# az network firewall update -g ${RG} -n ${FIREWALL} --private-ranges 0.0.0.0/0"
echo "# Always SNAT network rules regardless of destination:"
echo "# az network firewall update -g ${RG} -n ${FIREWALL} --private-ranges 255.255.255.255/32"

echo ""
echo "=== 4. Verify Auto-Learned SNAT Prefixes (Official PowerShell & Portal) ==="
echo "# Official Azure PowerShell verification command (requires Azure Route Server prerequisite):"
echo "# Get-AzFirewallLearnedIpPrefix -Name \"${FIREWALL}\" -ResourceGroupName \"${RG}\""
echo "# Azure Portal path: Azure Firewall -> Settings -> Learned SNAT IP Prefixes"
echo "# Note: Auto-learn SNAT refreshes learned prefixes every 30 minutes."

echo ""
echo "=== 5. Teardown Reminder ==="
echo "# If you opted into any Azure resources with Terraform, destroy them when finished:"
echo "# terraform destroy"
