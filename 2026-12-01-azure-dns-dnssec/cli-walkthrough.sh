#!/usr/bin/env bash
set -euo pipefail

# Azure Public DNS DNSSEC — Safe Dry-Run CLI Walkthrough
# Defaults to EXECUTE=0 (dry-run only). Set EXECUTE=1 ONLY for a non-production test zone.
# WARNING: Never sign a production zone in this lab, and never publish lab DS values at a real registrar.

EXECUTE="${EXECUTE:-0}"
SUBSCRIPTION_ID="${SUBSCRIPTION_ID:-your-subscription-id}"
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-azure-dns-dnssec-lab}"
PARENT_ZONE="${PARENT_ZONE:-dnssec-lab.example.com}"
CHILD_LABEL="${CHILD_LABEL:-secure}"
CHILD_ZONE="${CHILD_LABEL}.${PARENT_ZONE}"
SAMPLE_HOST="${SAMPLE_HOST:-server1.${PARENT_ZONE}}"

# Placeholders for parent DS publication when both parent and child zones are in Azure Public DNS
KEY_TAG="${KEY_TAG:-<key-tag>}"
ALGORITHM="${ALGORITHM:-13}"
DIGEST_TYPE="${DIGEST_TYPE:-2}"
DIGEST_VALUE="${DIGEST_VALUE:-<digest>}"

run_cmd() {
  echo "+ $*"
  if [ "$EXECUTE" = "1" ]; then
    eval "$@"
  fi
}

echo "=================================================================="
echo "Azure Public DNS DNSSEC CLI Walkthrough (EXECUTE=${EXECUTE})"
echo "Note: 'az network dns dnssec-config' is marked Experimental in Azure CLI."
if [ "$EXECUTE" != "1" ]; then
  echo "DRY-RUN MODE: Printing commands only. No Azure changes will be made."
fi
echo "=================================================================="
echo

echo "--- Step 1: Select Azure subscription ---"
run_cmd "az account set --subscription \"${SUBSCRIPTION_ID}\""
echo

echo "--- Step 2: Sign the parent (and optional child) Azure Public DNS zone ---"
run_cmd "az network dns dnssec-config create --resource-group \"${RESOURCE_GROUP}\" --zone-name \"${PARENT_ZONE}\""
run_cmd "az network dns dnssec-config show --resource-group \"${RESOURCE_GROUP}\" --zone-name \"${PARENT_ZONE}\""
echo

echo "--- Step 3: Extract DS (Delegation Signer) record info from the signed zone ---"
run_cmd "az network dns zone show --name \"${PARENT_ZONE}\" --resource-group \"${RESOURCE_GROUP}\" | jq '.signingKeys[] | select(.delegationSignerInfo != null) | .delegationSignerInfo'"
echo "# Or inspect DS records with dig:"
run_cmd "dig \"${PARENT_ZONE}\" DS +dnssec"
echo

echo "--- Step 4: (Child zone example) Add DS record in an Azure Public DNS parent zone ---"
echo "# Only if you own both parent (${PARENT_ZONE}) and child (${CHILD_ZONE}) in Azure Public DNS."
echo "# For a TLD parent (.com, .net, .org), register the DS record at your domain registrar instead."
run_cmd "az network dns record-set ds add-record --resource-group \"${RESOURCE_GROUP}\" --zone-name \"${PARENT_ZONE}\" --record-set-name \"${CHILD_LABEL}\" --key-tag \"${KEY_TAG}\" --algorithm \"${ALGORITHM}\" --digest \"${DIGEST_VALUE}\" --digest-type \"${DIGEST_TYPE}\""
echo

echo "--- Step 5: Inspect Azure-managed DNSSEC records (RRSIG, DNSKEY) ---"
echo "# Portal does NOT display DNSKEY/RRSIG/NSEC; do NOT use nslookup.exe (not DNSSEC-aware)."
run_cmd "dig \"${SAMPLE_HOST}\" +dnssec"
run_cmd "dig \"${PARENT_ZONE}\" DNSKEY +dnssec"
echo "# On Windows PowerShell:"
echo "# Resolve-DnsName ${SAMPLE_HOST} -dnssecok"
echo "# Resolve-DnsName ${PARENT_ZONE} -Type dnskey -dnssecok"
echo

echo "--- Step 6: Safe-Order Unsigning (CRITICAL ORDER) ---"
echo "# 1) FIRST remove the DS record from the parent zone (registrar or parent Azure DNS zone)."
echo "# 2) WAIT for the DS record TTL to expire and confirm status is 'Signed but not delegated'."
echo "# 3) ONLY THEN delete the DNSSEC configuration on the Azure Public DNS zone:"
run_cmd "az network dns dnssec-config delete --resource-group \"${RESOURCE_GROUP}\" --zone-name \"${PARENT_ZONE}\""
run_cmd "az network dns dnssec-config show --resource-group \"${RESOURCE_GROUP}\" --zone-name \"${PARENT_ZONE}\""
echo "# Expected output after unsigning: (NotFound) DNSSEC is not enabled for DNS zone '${PARENT_ZONE}'"
