#!/usr/bin/env bash
# Safe-by-default Azure CLI walkthrough for Azure ExpressRoute Metro
# Read-only discovery runs by default. Billable creation is gated behind ENABLE_CREATE=true.

set -euo pipefail

RG="rg-er-metro-lab-demo"
LOCATION="westeurope"
CIRCUIT_NAME="er-metro-circuit-lab"
PEERING_LOCATION="Amsterdam Metro"
PROVIDER="Megaport"
BANDWIDTH_MBPS=50
ENABLE_CREATE="${ENABLE_CREATE:-false}"

echo "=== 1. Read-only discovery: list ExpressRoute providers supporting Metro locations ==="
az network express-route list-service-providers \
  --query "[?contains(join(',', peeringLocations), 'Metro')].{Provider:name, MetroLocations:peeringLocations[?contains(@, 'Metro')]}" \
  --output table

echo ""
echo "=== 2. Read-only discovery: list ExpressRoute Direct port locations ==="
az network express-route port location list \
  --query "[?contains(name, 'Metro')].{Name:name, Address:address}" \
  --output table

if [[ "${ENABLE_CREATE}" != "true" ]]; then
  echo ""
  echo "SAFE MODE: ENABLE_CREATE is false. Skipping billable circuit creation."
  echo "To review the exact create command (BILLABLE as soon as a service key is issued):"
  echo "  az group create --name ${RG} --location ${LOCATION}"
  echo "  az network express-route create \\"
  echo "    --name ${CIRCUIT_NAME} \\"
  echo "    --resource-group ${RG} \\"
  echo "    --location ${LOCATION} \\"
  echo "    --peering-location \"${PEERING_LOCATION}\" \\"
  echo "    --provider \"${PROVIDER}\" \\"
  echo "    --bandwidth ${BANDWIDTH_MBPS} \\"
  echo "    --sku-tier Standard \\"
  echo "    --sku-family MeteredData"
  exit 0
fi

echo ""
echo "=== 3. Creating billable ExpressRoute Metro circuit (ENABLE_CREATE=true) ==="
az group create --name "${RG}" --location "${LOCATION}"
az network express-route create \
  --name "${CIRCUIT_NAME}" \
  --resource-group "${RG}" \
  --location "${LOCATION}" \
  --peering-location "${PEERING_LOCATION}" \
  --provider "${PROVIDER}" \
  --bandwidth "${BANDWIDTH_MBPS}" \
  --sku-tier Standard \
  --sku-family MeteredData

echo ""
echo "=== 4. Teardown reminder ==="
echo "ExpressRoute billing stops ONLY after you delete the circuit AND your provider de-provisions it:"
echo "  az network express-route delete --name ${CIRCUIT_NAME} --resource-group ${RG}"
echo "  az group delete --name ${RG} --yes --no-wait"
