# Azure Virtual Network TAP Practice Lab (Terraform + Azure CLI)

Safe-by-default practice lab for **Azure Virtual Network TAP (Terminal Access Point)** using Terraform (`azurerm` + `Azure/azapi`) and the official Azure CLI (`virtual-network-tap` extension).

## Cost & Safety Warning

By default, all billable toggles in `variables.tf` are `false`:

- `enable_vnet_tap = false`
- `enable_collector = false`
- `enable_source_vm = false`

A default `terraform apply` creates only the free networking foundation (Resource Group, Virtual Network, two Subnets, and a Collector Network Security Group permitting UDP 4789 from `VirtualNetwork`). It creates **zero** billable TAP, collector, load balancer, or VM resources.

If you opt in by setting `enable_source_vm = true`, `enable_collector = true`, and `enable_vnet_tap = true`, Azure bills for Virtual Network TAP (per monitored NIC per hour plus any applicable mirrored-data/peering charges), Virtual Machines, OS disks, and Internal Load Balancer until you delete them.

## Why Both `azurerm` and `azapi`?

HashiCorp's `azurerm` provider does not yet ship a native `azurerm_virtual_network_tap` resource. This lab uses:

- `hashicorp/azurerm` for the Resource Group, VNet, Subnets, NSG, optional VMs, and optional Standard Internal Load Balancer.
- `Azure/azapi` (Microsoft's official ARM provider) for `Microsoft.Network/virtualNetworkTaps@2024-05-01`.
- `tap-cli.sh` for the official Azure CLI rollout, one-time Public Preview source VM deallocate/start step, NIC TAP attachment (`az network nic vtap-config create`), verification, and teardown.

## Quick Start

1. Copy the example variables file:
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```
2. Run a safe-by-default plan and apply (zero billable TAP or collector resources):
   ```bash
   terraform init
   terraform plan
   terraform apply
   ```
3. To test live mirroring in a supported Public Preview region (for example `eastus2`, `eastus`, `westus3`, `centralus`, `westeurope`, `uksouth`):
   - Add your SSH public key to `terraform.tfvars`.
   - Set `enable_source_vm = true`, `enable_collector = true`, and `enable_vnet_tap = true`.
   - Choose a non-v6 VM SKU (default `Standard_D2s_v5`) because v6 VM SKUs are not supported as source VMs during Public Preview.
   - Run `terraform apply`.
   - Deallocate and start `vm-source-workload` once (required during Public Preview so the source NIC moves to fastpath), then attach the NIC TAP configuration with `az network nic vtap-config create` (see `tap-cli.sh`).
4. Verify mirrored VXLAN packets on the collector VM:
   ```bash
   sudo tcpdump -i eth0 -n udp port 4789 -c 20
   ```

## Destroy & Cleanup Guidance

Always remove the NIC TAP configuration first, then delete the Virtual Network TAP resource, then run `terraform destroy`:

```bash
az network nic vtap-config delete \
  --resource-group rg-vnet-tap-lab \
  --nic nic-source-vm \
  --name vtap-cfg-source \
  --subscription "$(az account show --query id -o tsv)"

az network vnet tap delete \
  --resource-group rg-vnet-tap-lab \
  --name vtap-lab-collector

terraform destroy
```

Confirm no TAP resources or VMs remain:

```bash
az network vnet tap list -o table
az vm list -g rg-vnet-tap-lab -o table
```

## Files Excluded from Version Control

`.gitignore` excludes `.terraform/`, `*.tfstate`, `*.tfstate.*`, `terraform.tfvars`, and secrets. Never commit state files or SSH private keys.
