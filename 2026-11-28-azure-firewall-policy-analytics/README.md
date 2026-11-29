# Azure Firewall Policy Analytics — Terraform & Azure CLI Practice Lab

> **COST WARNING — READ BEFORE RUNNING**
> - **Policy Analytics** bills hourly per policy until it is disabled (**$0.34246 USD/hour**, displayed as approximately **$250 USD/policy/month** at 730 hours, verified via the Azure Retail Prices API on November 28, 2026). A partial hour is billed as a full hour.
> - **Azure Firewall** compute and processed-data charges bill separately until the firewall is deleted (for example, in East US via the Azure Retail Prices API: Basic `$0.395/hr` + `$0.065/GB`, Standard `$1.25/hr` + `$0.016/GB`, Premium `$1.75/hr` + `$0.016/GB`; partial hours bill as full hours).
> - **Log Analytics** ingestion and retention bill separately.
> - **Safe Defaults:** In this lab, `enable_azure_firewall = false` and `enable_policy_analytics = false` by default so running `terraform plan` or `terraform apply` with default values does **not** create a live Azure Firewall and does **not** enable Policy Analytics. Destroy all resources immediately after testing.

## What This Lab Covers

1. Creating a Log Analytics workspace and an Azure Firewall Policy (`Basic` SKU by default — the lowest-cost SKU that supports Policy Analytics).
2. Opting in explicitly to deploy a minimal Azure Firewall with **Resource-specific** (`Dedicated`) diagnostic settings routing the three Policy Analytics aggregation categories (`AZFWNetworkRuleAggregation`, `AZFWApplicationRuleAggregation`, `AZFWNatRuleAggregation`) to the **same** Log Analytics workspace.
3. Enabling Policy Analytics either via Terraform (`insights` block on `azurerm_firewall_policy`) or in the Azure portal (`Policy analytics` -> `Configure Workspaces` -> `Enable Policy Analytics` -> select matching workspace -> `Save`).
4. Verifying log ingestion with KQL queries after the official **60-minute** initial hourly aggregation window.
5. Disabling Policy Analytics and destroying every lab resource cleanly.

## Prerequisites

- An Azure subscription with permissions to create Resource Groups, Log Analytics Workspaces, Virtual Networks, Azure Firewall, and Diagnostic Settings.
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/) (`az login`)
- [Terraform](https://developer.hashicorp.com/terraform) `>= 1.6.0`

## Step 1: Safe Default Plan (Zero Firewall / Zero Policy Analytics Charges)

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform plan
```

With the default `terraform.tfvars`:
- `enable_azure_firewall = false` (no firewall, no public IPs, no VNet)
- `enable_policy_analytics = false` (no Policy Analytics hourly billing)
- A single Firewall Policy associated with zero or one firewall incurs **$0** per-region policy fee.

## Step 2: Optional Live Test (Bills Hourly Until Destroyed)

Only if you explicitly want to test Policy Analytics live in your own subscription:

1. Edit `terraform.tfvars` and set:
   ```hcl
   enable_azure_firewall   = true
   enable_policy_analytics = true
   ```
2. Apply:
   ```bash
   terraform apply
   ```
3. **Alternative Portal Enablement** (if you leave `enable_policy_analytics = false` in Terraform and enable it in the portal):
   - Open your Firewall Policy in the Azure portal.
   - Select **Policy analytics** in the left table of contents.
   - Select **Configure Workspaces**.
   - Check **Enable Policy Analytics**.
   - Select the **same** Log Analytics workspace configured in your firewall's Diagnostic settings.
   - Select **Save**.

> **Important:** Policy Analytics only analyzes DNAT, Network, and Application rule hits **after** the feature is enabled. It cannot analyze rule hits from before enablement. First-time logs take up to **60 minutes** to appear because aggregation runs in the backend every hour.

## Step 3: Azure CLI Diagnostic Settings Reference

If you configure resource-specific diagnostic settings on an existing firewall using Azure CLI instead of Terraform:

```bash
az monitor diagnostic-settings create \
  --name "azfwpa-diag-resource-specific" \
  --resource "<FIREWALL_RESOURCE_ID>" \
  --workspace "<LOG_ANALYTICS_WORKSPACE_ID>" \
  --export-to-resource-specific true \
  --logs '[
    {"category":"AZFWNetworkRuleAggregation","enabled":true},
    {"category":"AZFWApplicationRuleAggregation","enabled":true},
    {"category":"AZFWNatRuleAggregation","enabled":true},
    {"category":"AZFWNetworkRule","enabled":true},
    {"category":"AZFWApplicationRule","enabled":true},
    {"category":"AZFWNatRule","enabled":true}
  ]'
```

## Step 4: Verify Required Aggregation Tables (KQL)

After waiting at least 60 minutes for the first hourly backend aggregation, run the queries in [`queries.kql`](queries.kql) inside Log Analytics or via Azure CLI:

```bash
az monitor log-analytics query \
  --workspace "<WORKSPACE_CUSTOMER_ID>" \
  --analytics-query "AZFWNetworkRuleAggregation | where TimeGenerated > ago(24h) | take 10"

az monitor log-analytics query \
  --workspace "<WORKSPACE_CUSTOMER_ID>" \
  --analytics-query "AZFWApplicationRuleAggregation | where TimeGenerated > ago(24h) | take 10"

az monitor log-analytics query \
  --workspace "<WORKSPACE_CUSTOMER_ID>" \
  --analytics-query "AZFWNatRuleAggregation | where TimeGenerated > ago(24h) | take 10"
```

## Step 5: Disable Policy Analytics & Destroy Everything

To stop all hourly billing immediately after testing:

1. If you enabled Policy Analytics manually in the portal, open **Policy analytics** -> **Configure Workspaces**, uncheck **Enable Policy Analytics**, and click **Save**.
2. Destroy all Terraform-managed resources:
   ```bash
   terraform destroy -auto-approve
   ```
3. Verify the resource group is gone:
   ```bash
   az group show --name rg-azfw-policy-analytics-lab
   ```
   (Expected: `ResourceGroupNotFound`.)

## Official Microsoft Sources

- [Azure Firewall Policy Analytics](https://learn.microsoft.com/en-us/azure/firewall/policy-analytics)
- [Azure Firewall features by SKU](https://learn.microsoft.com/en-us/azure/firewall/features-by-sku)
- [Azure Firewall Manager pricing](https://azure.microsoft.com/pricing/details/firewall-manager/)
- [Azure Firewall pricing](https://azure.microsoft.com/pricing/details/azure-firewall/)
- [Supported log categories for Microsoft.Network/azureFirewalls](https://learn.microsoft.com/en-us/azure/azure-monitor/reference/supported-logs/microsoft-network-azurefirewalls-logs)
- [Azure Policy built-ins for Azure Firewall](https://learn.microsoft.com/en-us/azure/firewall/firewall-azure-policy)
- [Azure Firewall Manager policy overview (Parent & Child policies)](https://learn.microsoft.com/en-us/azure/firewall-manager/policy-overview)
- [Azure Retail Prices API](https://prices.azure.com/api/retail/prices)
