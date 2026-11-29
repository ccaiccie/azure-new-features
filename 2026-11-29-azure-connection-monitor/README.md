# Azure Network Watcher Connection Monitor — Terraform & CLI Lab

This lab accompanies the **Network Technician** class on **Azure Network Watcher Connection Monitor**.

- **Intended Public Repo Path:** `https://github.com/ccaiccie/azure-new-features/tree/main/2026-11-29-azure-connection-monitor`
- **Safe by Default:** Both `enable_network` and `enable_connection_monitor` default to `false`, so a default `terraform plan` or `terraform apply` creates **zero** billable virtual machines, Network Watcher extensions, Connection Monitors, or Log Analytics workspaces.

## Architecture Created When Enabled

1. **Resource Group & Network Watcher** in the chosen region (`eastus` by default).
2. **Virtual Network, Subnet, and NSG** (`10.40.0.0/16`, `10.40.1.0/24`) with an outbound TCP 443 allow rule.
3. **Linux Source VM (`Standard_B1s`)** with the **Network Watcher Agent Linux** extension (`Microsoft.Azure.NetworkWatcher`).
4. **Log Analytics Workspace** (`PerGB2018`, 30-day retention) to store `NWConnectionMonitorTestResult` and `NWConnectionMonitorPathResult`.
5. **Connection Monitor (`cm-lab-tcp443`)** with:
   - Source endpoint: `src-vm-eastus` (Azure VM)
   - Destination endpoint: `dst-mslearn` (`learn.microsoft.com`)
   - Test configuration: `tc-tcp-443` (TCP port 443, 60-second frequency, `trace_route_enabled = true`, thresholds: 10% failed checks / 50 ms RTT)
   - Test group: `tg-vm-to-mslearn`
6. **Azure Monitor Metric Alert** watching `ChecksFailedPercent` above the configured threshold.

## Quick Start (Safe Dry Run)

```bash
terraform init
terraform validate
terraform plan
```

With default variables, `terraform plan` reports `No changes. Your infrastructure matches the configuration.`

## Deploying for Live Testing

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `enable_network = true`, `enable_connection_monitor = true`, and provide your own `ssh_public_key`.
3. Run:

```bash
terraform plan
terraform apply
```

4. Wait a few minutes for probes to populate `NWConnectionMonitorTestResult` and `NWConnectionMonitorPathResult` in Log Analytics.
5. Optionally follow [cli-walkthrough.sh](cli-walkthrough.sh) to inspect the monitor, simulate an outbound TCP 443 NSG block, and query the resulting hop-level `Issues` in Log Analytics.

## KQL Verification Queries

```kusto
NWConnectionMonitorTestResult
| where TimeGenerated > ago(30m)
| project TimeGenerated, TestGroupName, SourceName, DestinationName,
          TestResult, ChecksFailedPercent, AvgRoundTripTimeMs
| order by TimeGenerated desc
```

```kusto
NWConnectionMonitorPathResult
| where TimeGenerated > ago(30m)
| where isnotempty(Issues)
| project TimeGenerated, SourceName, DestinationName, Hops, Issues
| order by TimeGenerated desc
```

## Pricing and Scale Cautions

Per the official Azure Network Watcher pricing page:
- **0–10 Connection Monitor tests/month:** Free (included).
- **10–240,010 tests/month:** $0.30 per test per month (tiered lower above 240,010 tests).
- Additional charges apply for the source VM, Log Analytics data ingestion/retention beyond free allowances, and Azure Monitor alert rules.
- Scale limits per Connection Monitor resource: up to **20 test groups**, **100 sources and destinations**, and **20 test configurations** (up to **100 Connection Monitors** per region per subscription). Remember that tests multiply as `sources x destinations x test configurations` (and each VMSS instance counts individually).

## Teardown (Required After Testing)

Do not leave monitors, VMs, extensions, or workspaces running when you finish:

```bash
terraform destroy
```

Or flip `enable_network = false` and `enable_connection_monitor = false` in `terraform.tfvars` and run `terraform apply`, or delete the resource group via Azure CLI:

```bash
az network watcher connection-monitor delete --location eastus --name cm-lab-tcp443
az group delete --name rg-connmon-lab --yes --no-wait
```

## Official Microsoft Sources

- Connection Monitor Overview: https://learn.microsoft.com/en-us/azure/network-watcher/connection-monitor-overview
- Create a Connection Monitor: https://learn.microsoft.com/en-us/azure/network-watcher/connection-monitor-create
- Connected Machine / Hybrid Sources: https://learn.microsoft.com/en-us/azure/network-watcher/connection-monitor-connected-machine
- Azure Network Watcher Pricing: https://azure.microsoft.com/en-us/pricing/details/network-watcher/
