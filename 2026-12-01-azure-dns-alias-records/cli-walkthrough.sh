#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure DNS alias records.
# Dry-run by default (EXECUTE=0): prints commands without modifying Azure.
# WARNING: Never run against a production DNS zone or production alias targets.

set -euo pipefail

EXECUTE="${EXECUTE:-0}"
LOCATION="${LOCATION:-eastus}"
RG_NAME="${RG_NAME:-rg-azure-dns-alias-lab}"
ZONE_NAME="${ZONE_NAME:-lab-alias-example.com}"
PIP_NAME="${PIP_NAME:-pip-alias-lab-01}"
RECORD_TTL="${RECORD_TTL:-300}"

run_cmd() {
  echo "+ $*"
  if [[ "$EXECUTE" == "1" ]]; then
    eval "$@"
  fi
}

echo "======================================================================"
echo "Azure DNS Alias Records — CLI Walkthrough (EXECUTE=${EXECUTE})"
if [[ "$EXECUTE" != "1" ]]; then
  echo "DRY-RUN MODE: No Azure commands will be executed. Set EXECUTE=1 to run."
fi
echo "WARNING: Use an isolated sandbox subscription and non-production zone."
echo "======================================================================"

echo ""
echo "# 1. Register Microsoft.Network provider (required in BOTH subs if cross-sub)"
run_cmd "az provider show --namespace Microsoft.Network --query registrationState -o tsv"
run_cmd "az provider register --namespace Microsoft.Network"

echo ""
echo "# 2. Create sandbox resource group and public Azure DNS zone"
run_cmd "az group create --name \"${RG_NAME}\" --location \"${LOCATION}\""
run_cmd "az network dns zone create --resource-group \"${RG_NAME}\" --name \"${ZONE_NAME}\""

echo ""
echo "# 3. Create a Standard SKU Public IP address"
run_cmd "az network public-ip create --resource-group \"${RG_NAME}\" --name \"${PIP_NAME}\" --sku Standard --allocation-method Static --location \"${LOCATION}\""

echo ""
echo "# 4. Create an A alias record (web01) pointing to the Standard SKU Public IP"
if [[ "$EXECUTE" == "1" ]]; then
  PIP_ID="$(az network public-ip show --resource-group "${RG_NAME}" --name "${PIP_NAME}" --query id -o tsv)"
else
  PIP_ID="<standard-public-ip-resource-id>"
fi
run_cmd "az network dns record-set a create --resource-group \"${RG_NAME}\" --zone-name \"${ZONE_NAME}\" --name web01 --ttl ${RECORD_TTL} --target-resource \"${PIP_ID}\""

echo ""
echo "# 5. Create a zone apex (@) A alias record pointing to the Standard SKU Public IP"
run_cmd "az network dns record-set a create --resource-group \"${RG_NAME}\" --zone-name \"${ZONE_NAME}\" --name \"@\" --ttl ${RECORD_TTL} --target-resource \"${PIP_ID}\""

echo ""
echo "# 6. Create a same-zone target A record (server) and alias A record (test -> server)"
run_cmd "az network dns record-set a add-record --resource-group \"${RG_NAME}\" --zone-name \"${ZONE_NAME}\" --record-set-name server --ipv4-address 10.10.10.10 --ttl ${RECORD_TTL}"
if [[ "$EXECUTE" == "1" ]]; then
  SERVER_RR_ID="$(az network dns record-set a show --resource-group "${RG_NAME}" --zone-name "${ZONE_NAME}" --name server --query id -o tsv)"
else
  SERVER_RR_ID="<same-zone-server-a-record-id>"
fi
run_cmd "az network dns record-set a create --resource-group \"${RG_NAME}\" --zone-name \"${ZONE_NAME}\" --name test --ttl ${RECORD_TTL} --target-resource \"${SERVER_RR_ID}\""

echo ""
echo "# 7. Control-plane inspection (verify targetResource binding)"
run_cmd "az network dns record-set a show --resource-group \"${RG_NAME}\" --zone-name \"${ZONE_NAME}\" --name web01 --query \"{name:name,ttl:ttl,targetResource:targetResource.id}\" -o json"
run_cmd "az network dns record-set a show --resource-group \"${RG_NAME}\" --zone-name \"${ZONE_NAME}\" --name test --query \"{name:name,ttl:ttl,targetResource:targetResource.id}\" -o json"

echo ""
echo "# 8. Data-plane DNS verification against Azure DNS authoritative name servers"
run_cmd "az network dns zone show --resource-group \"${RG_NAME}\" --name \"${ZONE_NAME}\" --query nameServers -o tsv"
echo "# Example: nslookup web01.${ZONE_NAME} <azure-dns-name-server>"
echo "# Example: nslookup ${ZONE_NAME} <azure-dns-name-server>"
echo "# Example: nslookup test.${ZONE_NAME} <azure-dns-name-server>"

echo ""
echo "# 9. Cleanup: delete the sandbox resource group when finished"
echo "# az group delete --name \"${RG_NAME}\" --yes --no-wait"
