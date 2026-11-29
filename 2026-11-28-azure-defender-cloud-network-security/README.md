# Microsoft Defender for Cloud: Network Security Posture Practice Lab

Practice Terraform (`azurerm`) and Azure CLI lab for **Microsoft Defender for Cloud network security posture**: internet exposure analysis, attack path analysis, NSG remediation, and turning Defender CSPM off cleanly.

## Cost Warning

- **Defender CSPM bills per protected resource across the entire Azure subscription** (including running VMs/VMSS, storage accounts with blob containers or file shares, SQL/PostgreSQL/MySQL/Synapse databases, and opt-in serverless workloads).
- **This lab defaults to `enable_defender_cspm = false`** so running `terraform apply` does **not** change your subscription's Defender CSPM pricing tier unless you explicitly opt in.
- **The lab VM (`Standard_B1s`), Standard Public IP, and OS disk bill until they are destroyed.** Destroy the lab as soon as you finish testing.

## What This Lab Builds

1. A dedicated resource group (`rg-defender-netsec-lab` by default).
2. A virtual network (`10.42.0.0/16`) and subnet (`10.42.1.0/24`).
3. A Standard Public IP attached to a small Ubuntu 24.04 LTS VM (`Standard_B1s`).
4. A Network Security Group (`defnetlab-nsg`) controlled by `var.allow_open_ssh`:
   - **Phase 1 (`allow_open_ssh = true`, default):** allows inbound TCP 22 from `*` (wide internet exposure).
   - **Phase 2 (`allow_open_ssh = false`):** restricts inbound TCP 22 to `var.trusted_admin_cidr` (default RFC 5737 example `198.51.100.10/32`; replace with your own admin egress IP `/32` if you need SSH access).
5. **Opt-in only (`enable_defender_cspm = false` by default):** `azurerm_security_center_subscription_pricing` with `resource_type = "CloudPosture"`, `tier = "Standard"`, and the `AgentlessVmScanning` extension.

## Prerequisites

- Terraform `>= 1.5.0`
- Azure CLI (`az login` and `az account set --subscription <SUBSCRIPTION_ID>`)
- An SSH public key (for example `~/.ssh/id_ed25519.pub`)
- To view Attack Path Analysis, Internet Exposure Analysis, and Cloud Security Explorer, the subscription needs the paid **Defender CSPM** plan with **Agentless scanning for machines** enabled (enabling agentless scanning requires the **Subscription Owner** role).

## Phase 1: Deploy the Exposed Lab VM

```bash
cd lab
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars to paste your own ssh_public_key.
# Keep enable_defender_cspm = false unless you intentionally want subscription-wide billing.

terraform init
terraform plan
terraform apply
```

Inspect the NSG rule with Azure CLI:

```bash
az network nsg rule list \
  --resource-group rg-defender-netsec-lab \
  --nsg-name defnetlab-nsg \
  --output table
```

Check your subscription's current Defender CSPM tier (read-only):

```bash
az security pricing show --name CloudPosture --output table
```

### Optional: Enable Defender CSPM (Paid, Subscription-Wide)

If your test subscription does not already have Defender CSPM enabled and you explicitly accept subscription-wide per-resource billing:

- **Option A (Terraform opt-in):** set `enable_defender_cspm = true` in `terraform.tfvars` and run `terraform apply`.
- **Option B (Azure CLI):**

```bash
az security pricing create --name CloudPosture --tier Standard
```

Then in the Azure portal, verify **Microsoft Defender for Cloud > Environment settings > [your subscription] > Defender plans > Defender CSPM > Settings** shows **Agentless scanning for machines** turned **On**.

### Observe the Exposure Finding

- **Azure portal:**
  - **Microsoft Defender for Cloud > Attack path analysis**
  - **Microsoft Defender for Cloud > Cloud Security Explorer** (query virtual machines with internet exposure or use the **Exposure width** insight)
  - **Microsoft Defender for Cloud > Recommendations**
- **Microsoft Defender portal:**
  - **Exposure Management > Attack surface > Attack paths** (Overview, Attack paths list, and Choke points views)

Note that Cloud Security Explorer uses daily snapshot publishing, and attack path updates after remediation can take up to 24 hours.

## Phase 2: Remediate the NSG Exposure

Restrict inbound TCP 22 from `*` to your trusted admin CIDR:

```bash
terraform apply -var="allow_open_ssh=false" -var="trusted_admin_cidr=198.51.100.10/32"
```

Verify the updated NSG rule:

```bash
az network nsg rule list \
  --resource-group rg-defender-netsec-lab \
  --nsg-name defnetlab-nsg \
  --output table
```

After the NSG rule is narrowed (or the public IP is removed), Defender for Cloud re-evaluates internet exposure and attack paths. Per Microsoft Learn, once an attack path is resolved, it can take **up to 24 hours** to be removed from the Attack Path Analysis list.

## Tear-Down and Cleanup

1. Destroy all lab resources (if you opted into `enable_defender_cspm = true`, deleting `azurerm_security_center_subscription_pricing.defender_cspm` also resets `CloudPosture` to `Free`):

```bash
terraform destroy
```

2. If you enabled Defender CSPM via the Azure portal or Azure CLI, turn it back off to **Free** so subscription-wide billing stops:

```bash
az security pricing create --name CloudPosture --tier Free
```

3. Verify the plan tier is back to `Free` and the resource group is gone:

```bash
az security pricing show --name CloudPosture --output table
az group exists --name rg-defender-netsec-lab
```

## Official Sources

- Internet exposure analysis: https://learn.microsoft.com/en-us/azure/defender-for-cloud/internet-exposure-analysis
- Identify and remediate attack paths: https://learn.microsoft.com/en-us/azure/defender-for-cloud/how-to-manage-attack-path
- Security explorer and attack paths concepts: https://learn.microsoft.com/en-us/azure/defender-for-cloud/concept-attack-path
- What is Cloud Security Posture Management (CSPM): https://learn.microsoft.com/en-us/azure/defender-for-cloud/concept-cloud-security-posture-management
- Protect your resources with Defender CSPM: https://learn.microsoft.com/en-us/azure/defender-for-cloud/tutorial-enable-cspm-plan
- Risk prioritization: https://learn.microsoft.com/en-us/azure/defender-for-cloud/risk-prioritization
- Build queries with Cloud Security Explorer: https://learn.microsoft.com/en-us/azure/defender-for-cloud/how-to-manage-cloud-security-explorer
- Defender for Cloud release notes: https://learn.microsoft.com/en-us/azure/defender-for-cloud/release-notes
- Azure CLI `az security pricing`: https://learn.microsoft.com/en-us/cli/azure/security/pricing
- Terraform `azurerm_security_center_subscription_pricing`: https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/security_center_subscription_pricing
