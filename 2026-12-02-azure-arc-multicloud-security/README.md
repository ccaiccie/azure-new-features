# Azure Arc Multicloud Security — Safe-by-Default Lab

This lab accompanies the Network Technician lecture on **Azure Arc Multicloud Security**: onboarding AWS EC2 and Google Cloud virtual machines through the Azure Arc multicloud connector, auditing configuration drift with Security Baselines (preview) via Azure Policy and Machine Configuration, enrolling eligible Windows Server and SQL Server instances in Extended Security Updates (ESU), and planning for the coming-soon Network Security Perimeter integration during Arc server onboarding.

## Cost and Safety Warning

- **Zero resources by default:** Every `enable_*` variable in `variables.tf` defaults to `false`. Running `terraform plan` or `terraform apply` with defaults creates **zero** billable Azure resources.
- **Dry-run CLI by default:** `cli-walkthrough.sh` defaults to `EXECUTE=0` and only prints read-only inspection commands unless you explicitly pass `EXECUTE=1`.
- **Billing reminders from official Microsoft documentation:**
  - The multicloud connector itself is free, but integrated Azure services (such as Machine Configuration for Arc-enabled servers and Azure Monitor) incur their own charges.
  - AWS Arc onboarding deploys a configurable AWS Lambda function that may incur minimal AWS costs; GCP Arc onboarding uses Google Cloud VM Manager / OS Config agent, which incurs GCP usage costs.
  - Windows Server ESU and SQL Server ESU require separate coverage and carry their own licensing/billing obligations.

## What Is Included

| File | Purpose |
| --- | --- |
| `versions.tf` | Terraform and `azurerm` provider version constraints |
| `variables.tf` | Input variables with all `enable_*` flags defaulting to `false` |
| `main.tf` | Opt-in resource group, Azure Arc Private Link Scope, and subscription-scope Azure Policy assignment |
| `outputs.tf` | Zero-cost verification output, enabled component list, and documented region-mapping examples |
| `terraform.tfvars.example` | Safe example variable file (copy to `terraform.tfvars` only if opting in) |
| `cli-walkthrough.sh` | Safe dry-run (`EXECUTE=0`) Azure CLI and Azure Resource Graph inspection walkthrough |
| `.gitignore` | Prevents committing Terraform state, secret files, or local `tfvars` |

## Quick Start (Zero-Cost Validation)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
```

To review the read-only Azure CLI and Azure Resource Graph queries without running them:

```bash
chmod +x cli-walkthrough.sh
./cli-walkthrough.sh
```

To execute the read-only inspection commands against your own signed-in Azure CLI session:

```bash
EXECUTE=1 SUBSCRIPTION_ID="<your-subscription-id>" RESOURCE_GROUP="AWS_<your-account-id>" ./cli-walkthrough.sh
```

## Official Documentation References

- From Visibility to Action: Azure Arc Portal Updates at Ignite 2026: https://techcommunity.microsoft.com/blog/azurearcblog/from-visibility-to-action-azure-arc-portal-updates-at-ignite-2026/4578065
- What is Multicloud connector enabled by Azure Arc: https://learn.microsoft.com/en-us/azure/azure-arc/multicloud-connector/overview
- Onboard VMs to Azure Arc through the multicloud connector: https://learn.microsoft.com/en-us/azure/azure-arc/multicloud-connector/onboard-multicloud-vms-arc
- Attach Windows Server Extended Security Updates licenses with the multicloud connector: https://learn.microsoft.com/en-us/azure/azure-arc/multicloud-connector/multicloud-extended-security-updates
- Manage SQL Server licensing and subscribe to Extended Security Updates with the multicloud connector: https://learn.microsoft.com/en-us/azure/azure-arc/multicloud-connector/multicloud-extended-security-updates-sql-server
- Security Baselines Overview (Machine Configuration): https://learn.microsoft.com/en-us/azure/governance/machine-configuration/how-to/assign-security-baselines/overview-page
- What is Azure Machine Configuration: https://learn.microsoft.com/en-us/azure/governance/machine-configuration/overview/01-overview-concepts
- View Machine Configuration Compliance Reporting: https://learn.microsoft.com/en-us/azure/governance/machine-configuration/how-to/view-compliance
- What is a network security perimeter: https://learn.microsoft.com/en-us/azure/private-link/network-security-perimeter-concepts
- `az connectedmachine` CLI reference: https://learn.microsoft.com/en-us/cli/azure/connectedmachine?view=azure-cli-latest
