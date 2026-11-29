# Azure ExpressRoute Metro — Safe-by-Default Terraform & Azure CLI Lab

This lab demonstrates how to model and inspect **Azure ExpressRoute Metro** (high-resiliency, dual-homed connectivity across two distinct peering locations in the same metropolitan area) using Terraform (`azurerm`) and the Azure CLI.

## Safety First (Zero Billable Resources by Default)

ExpressRoute circuits begin billing **as soon as a service key is issued**, and billing stops only after you request deletion **and** your connectivity provider de-provisions the circuit. ExpressRoute Direct ports, Virtual Network Gateways, and Standard Public IPs also bill until deleted.

All billable resource flags in this lab default to `false`:

- `enable_network = false`
- `enable_metro_circuit = false`
- `enable_metro_direct_port = false`

Running `terraform init` and `terraform plan` (or `terraform apply`) with the default variables creates **zero billable resources**.

## Files

- `versions.tf` — Terraform and `azurerm` provider version constraints.
- `variables.tf` — Input variables and safety flags, including `metro_peering_location` (default `"Amsterdam Metro"`).
- `main.tf` — Gated definitions for a partner-backed `azurerm_express_route_circuit`, an `azurerm_express_route_port` (Direct Metro), and an optional VNet + zone-redundant `ErGw1AZ` gateway.
- `outputs.tf` — Displays safety status and selected Metro parameters.
- `terraform.tfvars.example` — Sample variable file keeping all billable flags `false`.
- `scripts/metro-cli-walkthrough.sh` — Read-only Azure CLI discovery (`list-service-providers` and `port location list`) plus gated creation and teardown commands.

## Safe Walkthrough (No Azure Charges)

```bash
cd lab
terraform init -backend=false
terraform validate
terraform plan
```

You should see `No changes. Your infrastructure matches the configuration.` (0 to add, 0 to change, 0 to destroy) when running against an authenticated subscription with default flags.

## Inspecting Valid Metro Locations and Active Providers (Read-Only CLI)

Before provisioning a real Metro circuit, always query live provider availability. Remember the official Microsoft Learn note: some providers listed in the Metro table are marked as future availability, and circuit creation is expected to fail until they become active.

```bash
bash scripts/metro-cli-walkthrough.sh
```

## Optional: Provisioning and Teardown (Billable)

Only enable a billable flag if you have an active subscription budget and a connectivity provider ready to provision (or are intentionally testing in a funded lab):

```bash
# Example: preview only — do NOT apply unless you intend to pay for the circuit
terraform plan -var="enable_metro_circuit=true"
```

### Cleanup / Destroy Guidance

1. If a connectivity provider provisioned the circuit, coordinate de-provisioning with the provider first.
2. Delete the Azure resources:

```bash
terraform destroy
```

Or with Azure CLI:

```bash
az network express-route delete --name er-metro-circuit-lab --resource-group rg-er-metro-lab-demo
az group delete --name rg-er-metro-lab-demo --yes --no-wait
```

3. Confirm in the Azure portal that no ExpressRoute circuits, Direct ports, Virtual Network Gateways, or Public IPs remain in `rg-er-metro-lab-demo`.

## Official Documentation

- About ExpressRoute Metro: https://learn.microsoft.com/en-us/azure/expressroute/metro
- Design and architect Azure ExpressRoute for resiliency: https://learn.microsoft.com/en-us/azure/expressroute/design-architecture-for-resiliency
- Quickstart: Create and modify ExpressRoute circuits: https://learn.microsoft.com/en-us/azure/expressroute/expressroute-howto-circuit-portal-resource-manager
- Create Azure ExpressRoute Direct: https://learn.microsoft.com/en-us/azure/expressroute/how-to-expressroute-direct-portal
- Migrate to a new ExpressRoute circuit: https://learn.microsoft.com/en-us/azure/expressroute/circuit-migration
- Azure ExpressRoute pricing: https://azure.microsoft.com/en-us/pricing/details/expressroute/
