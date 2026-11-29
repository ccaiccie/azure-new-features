# Azure Application Gateway Mutual TLS (mTLS) Practice Lab

Safe-by-default Terraform and Azure CLI lab for **Azure Application Gateway v2** client certificate authentication (mutual TLS), covering SSL profiles, **Strict** and **Passthrough** modes, trusted client CA uploads, optional issuer DN and OCSP checks, client certificate server variables, verification, and full teardown.

> **Cost Warning:** Azure Application Gateway v2 (`Standard_v2` / `WAF_v2`) and associated resources (such as a Static Standard Public IP) bill continuously until they are deleted, and partial hours are billed as full hours per the official Azure Application Gateway pricing page. By default, `enable_application_gateway = false`, so running `terraform plan` or `terraform apply` without editing variables creates **zero billable Application Gateway resources**. Always run `terraform destroy` (or `az group delete`) immediately after testing.

---

## Official Microsoft & HashiCorp Sources

- Overview of mutual authentication with Application Gateway: https://learn.microsoft.com/en-us/azure/application-gateway/mutual-authentication-overview
- Deploy an Application Gateway with mTLS passthrough listener (ARM template, API `2025-03-01`): https://learn.microsoft.com/en-us/azure/application-gateway/mutual-authentication-arm-template
- Configure mutual authentication with Application Gateway through PowerShell: https://learn.microsoft.com/en-us/azure/application-gateway/mutual-authentication-powershell
- Troubleshoot mutual authentication errors in Azure Application Gateway: https://learn.microsoft.com/en-us/troubleshoot/azure/application-gateway/mutual-authentication-troubleshooting
- Application Gateway TLS policy overview: https://learn.microsoft.com/en-us/azure/application-gateway/application-gateway-ssl-policy-overview
- Rewrite HTTP headers and URL (mutual authentication server variables): https://learn.microsoft.com/en-us/azure/application-gateway/rewrite-http-headers-url
- Azure Application Gateway pricing: https://azure.microsoft.com/en-us/pricing/details/application-gateway/
- HashiCorp `azurerm_application_gateway` resource reference: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/application_gateway

---

## Prerequisites

- Azure sandbox subscription + Azure CLI (`az login`)
- Terraform `>= 1.6.0`
- OpenSSL (to generate local lab test certificates)
- `curl` (to test trusted vs. untrusted client requests)

---

## Step 1: Generate Local Lab Certificates (Do Not Commit `certs/`)

Run the following OpenSSL commands inside `lab/` to create a self-signed test server PFX (for the HTTPS listener) and a private Client CA + Client Leaf certificate (with `CA:TRUE` on the CA and `clientAuth` EKU on the leaf):

```bash
mkdir -p certs

# 1. Server certificate for the Application Gateway HTTPS listener (PFX)
openssl req -x509 -newkey rsa:2048 -nodes \
  -keyout certs/server.key -out certs/server.pem -days 7 \
  -subj "/CN=mtls-lab.local"
openssl pkcs12 -export -out certs/server.pfx \
  -inkey certs/server.key -in certs/server.pem \
  -passout pass:LabOnlyPass123!

# 2. Private Client Root CA (Basic Constraints CA:TRUE)
openssl req -x509 -newkey rsa:2048 -nodes \
  -keyout certs/client-ca.key -out certs/client-ca-chain.pem -days 7 \
  -subj "/CN=Lab-Client-Root-CA" \
  -addext "basicConstraints=critical,CA:TRUE" \
  -addext "keyUsage=critical,keyCertSign,cRLSign"

# 3. Trusted Client Leaf Certificate (EKU: clientAuth)
openssl req -newkey rsa:2048 -nodes \
  -keyout certs/client-leaf.key -out certs/client-leaf.csr \
  -subj "/CN=mike-lab-client"
openssl x509 -req -in certs/client-leaf.csr \
  -CA certs/client-ca-chain.pem -CAkey certs/client-ca.key -CAcreateserial \
  -out certs/client-leaf.pem -days 7 \
  -extfile <(printf "extendedKeyUsage=clientAuth\n")
```

Verify the uploaded CA file meets Microsoft Learn requirements (PEM format, `<= 25 KB`, `CA:TRUE`, one root CA, no private key):

```bash
ls -lh certs/client-ca-chain.pem
openssl x509 -in certs/client-ca-chain.pem -text -noout | grep -A 2 "Basic Constraints"
```

---

## Step 2: Safe-by-Default Terraform Plan (Zero Billable Resources)

```bash
terraform init
terraform plan
```

With default variables (`enable_application_gateway = false`), Terraform plans **0 resources to add**.

---

## Step 3: Deploy in Your Sandbox Subscription

1. Copy `terraform.tfvars.example` to `terraform.tfvars`:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Set `enable_application_gateway = true`, update `server_pfx_password` to match the PFX password you created in Step 1, and set `backend_fqdn` to your test backend.
3. Choose your mode:
   - **Strict mode**: `client_authentication_mode = "Strict"`, `verify_client_certificate_issuer_dn = true` (optional).
   - **Passthrough mode**: `client_authentication_mode = "Passthrough"`, `verify_client_certificate_issuer_dn = false`, `verify_client_certificate_revocation = null`.
4. Apply:
   ```bash
   terraform plan
   terraform apply
   ```

> **Azure CLI / ARM Note:** See `cli-commands.sh` for official Azure CLI Strict-mode and OCSP commands. Per official Microsoft Learn documentation, PowerShell and Azure CLI support for Passthrough configuration are currently unavailable; use the Azure portal or an ARM template with API version `2025-03-01` or later (see `arm-passthrough-example.json`).

---

## Step 4: Verify Trusted vs. Untrusted Client Requests

Grab the public IP from Terraform output:

```bash
APPGW_IP=$(terraform output -raw application_gateway_public_ip)
```

1. **Trusted client (positive test):**
   ```bash
   curl -vk --cert ./certs/client-leaf.pem --key ./certs/client-leaf.key "https://${APPGW_IP}/"
   ```
   - Expected in Strict mode: TLS handshake succeeds and backend responds (e.g., HTTP 200); access log `sslClientVerify` shows `SUCCESS`.

2. **No client certificate (negative test):**
   ```bash
   curl -vk "https://${APPGW_IP}/"
   ```
   - Expected in Strict mode: **HTTP 400 Bad Request** returned by Application Gateway; access log `sslClientVerify` shows `NONE`.
   - Expected in Passthrough mode: request reaches backend with `{var_client_certificate_verification}` = `NONE`.

3. **OpenSSL handshake inspection:**
   ```bash
   openssl s_client -connect "${APPGW_IP}:443" \
     -cert ./certs/client-leaf.pem -key ./certs/client-leaf.key -verify_return_error
   ```

---

## Step 5: Destroy Everything (Stop Billing)

Immediately destroy all resources after verification:

```bash
terraform destroy
```

If you deployed via Azure CLI or ARM template instead:

```bash
az group delete --name rg-appgw-mtls-lab --yes --no-wait
```

Confirm in the Azure portal or with `az resource list --resource-group rg-appgw-mtls-lab` that zero resources remain.
