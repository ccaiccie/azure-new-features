#!/usr/bin/env bash
# Reference Azure CLI commands for Application Gateway v2 Mutual TLS (Strict mode)
# Note: Per official Microsoft Learn docs, Azure CLI and PowerShell support for
# mTLS Passthrough mode is currently unavailable. Use Azure Portal or ARM template
# (API version 2025-03-01 or later) for Passthrough mode.

set -euo pipefail

RG="rg-appgw-mtls-lab"
GW="mtls-lab-appgw"
CLIENT_CA_FILE="./certs/client-ca-chain.pem"

# 1. Upload trusted client CA chain (PEM or CER, <= 25 KB, one chain per file, no private key)
az network application-gateway client-cert add \
  --resource-group "$RG" \
  --gateway-name "$GW" \
  --name "trusted-client-ca-chain" \
  --data "$CLIENT_CA_FILE"

# 2. Create SSL profile referencing the trusted client CA and enabling issuer DN check
az network application-gateway ssl-profile add \
  --resource-group "$RG" \
  --gateway-name "$GW" \
  --name "mtls-ssl-profile" \
  --trusted-client-certificates "trusted-client-ca-chain" \
  --client-auth-configuration verify_client_cert_issuer_dn=true

# 3. Optional: enable OCSP revocation check (CRL is not supported; portal UI currently unavailable)
az network application-gateway update \
  --resource-group "$RG" \
  --name "$GW" \
  --set "sslProfiles[0].clientAuthConfiguration.verifyClientRevocation=OCSP"

# 4. Associate SSL profile with HTTPS listener
az network application-gateway http-listener update \
  --resource-group "$RG" \
  --gateway-name "$GW" \
  --name "mtls-https-listener" \
  --ssl-profile "mtls-ssl-profile"

# 5. Test trusted client certificate (expect HTTP 200)
# curl -vk --cert ./certs/client-leaf.pem --key ./certs/client-leaf.key https://<APPGW_PUBLIC_IP>/

# 6. Test missing client certificate (expect HTTP 400 in Strict mode)
# curl -vk https://<APPGW_PUBLIC_IP>/

# 7. Clean up ALL billable resources
# az group delete --name "$RG" --yes --no-wait
