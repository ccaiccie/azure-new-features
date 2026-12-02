# Azure Bastion Native Client Connections — Safe-by-Default Lab

This lab demonstrates how to plan and validate **Azure Bastion Native Client Support** using Terraform and the Azure CLI, strictly following the official Microsoft Learn documentation.

## Cost and Safety Warning

> **Important:** Per the official Microsoft Learn documentation, **Azure Bastion hourly pricing starts from the moment Bastion is deployed, regardless of outbound data usage.**
>
> This lab is **safe by default**:
> - Every `enable_*` variable in `variables.tf` defaults to `false`, so `terraform apply` creates **zero billable resources** unless you explicitly opt in.
> - `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode), printing the documented Azure CLI commands without executing them.
> - If you opt in to deploy Azure Bastion in your own subscription for testing, delete the resource group immediately after you finish.

## What This Lab Covers

- Planning an `AzureBastionSubnet` (`/26` minimum per official docs), a Standard Static Public IP, the official required `AzureBastionSubnet` NSG rules, and an Azure Bastion host (`Standard` or `Premium` SKU).
- Enabling Native Client Support (`tunneling_enabled`) and optional IP-based connection (`ip_connect_enabled`) via Terraform or `az network bastion update --enable-tunneling`.
- Reviewing documented Azure CLI connection commands:
  - `az network bastion rdp`
  - `az network bastion ssh` (`--auth-type ssh-key`, `--auth-type AAD`, `--auth-type password`)
  - `az network bastion tunnel` (`--resource-port` and local `--port`)
  - Optional `--target-ip-address` targeting when IP-based connection is enabled.

## Quick Verification (Zero Cost)

```bash
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Key Documented Limitations

- **SKU requirement:** Native Client Support and IP-based connection require the **Standard** or **Premium** SKU.
- **No Cloud Shell:** Connecting using a native client is not supported on Azure Cloud Shell.
- **No Key Vault SSH private keys:** Download the private key to a local file before signing in to a Linux VM with `--auth-type ssh-key`.
- **No session recording:** Session recording (and SSH command logging) is not available for native client connections at this time.
- **IP-based targeting limits:** No force tunneling (`0.0.0.0/0` over VPN/ExpressRoute), no UDR on `AzureBastionSubnet`, no custom ports/protocols for native-client IP-based connections, and no Microsoft Entra authentication for RDP via IP address.

## Official Microsoft Learn References

- Configure Bastion for native client connections: https://learn.microsoft.com/en-us/azure/bastion/native-client
- About Azure Bastion IP-based connection: https://learn.microsoft.com/en-us/azure/bastion/connect-ip-address
- What is Azure Bastion: https://learn.microsoft.com/en-us/azure/bastion/bastion-overview
- Azure Bastion FAQ: https://learn.microsoft.com/en-us/azure/bastion/bastion-faq
- Configuration settings: https://learn.microsoft.com/en-us/azure/bastion/configuration-settings
- Quickstart: Deploy Azure Bastion from the Azure portal: https://learn.microsoft.com/en-us/azure/bastion/quickstart-host-portal
- Working with NSG access and Azure Bastion: https://learn.microsoft.com/en-us/azure/bastion/bastion-nsg
- az network bastion CLI reference: https://learn.microsoft.com/en-us/cli/azure/network/bastion?view=azure-cli-latest
