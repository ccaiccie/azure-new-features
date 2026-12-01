# Azure Load Balancer & Azure NAT Gateway — Safe-by-Default Terraform Lab

This Terraform skeleton accompanies the **Network Technician** class:
*Azure Load Balancer and NAT Gateway Deep Dive: SNAT, Outbound Rules, and HA Ports*.

Intended repository path:
`https://github.com/ccaiccie/azure-new-features/tree/main/2026-12-01-azure-load-balancer-nat-gateway-deep-dive`

---

## Safe-by-Default Cost Guardrail

By default, **both billable feature flags are set to `false`**:

- `enable_load_balancer = false`
- `enable_nat_gateway = false`

Running `terraform plan` or `terraform apply` with defaults creates **zero billable Load Balancers, zero NAT Gateways, and zero Public IP Prefixes**. Only the free Resource Group, Virtual Network, and two private subnets (`default_outbound_access_enabled = false`) are planned.

You do **not** need to provision real paid Azure resources to complete the class walkthrough.

### Cost Warning (If You Opt In)

If you set `enable_load_balancer = true` or `enable_nat_gateway = true`:

- **Standard Load Balancer**: Hourly rule charges apply when rules are configured (e.g., first 5 rules bundled, plus per-GB data processed). Partial hours bill as full hours.
- **Azure NAT Gateway**: Hourly resource charges begin **immediately upon creation**—even if no subnets or VMs are sending traffic—plus per-GB data processed (outbound and return).
- **Public IP Prefix**: Hourly per-IP charge for every IP in the allocated prefix (a `/30` reserves 4 static public IPs).

Verify exact rates for your region on the official [Azure Load Balancer Pricing](https://azure.microsoft.com/en-us/pricing/details/load-balancer/) and [Azure NAT Gateway Pricing](https://azure.microsoft.com/en-us/pricing/details/azure-nat-gateway/) pages before opting in, and **destroy test resources the same day**.

---

## Architecture Included

1. **Private Virtual Network Skeleton (`main.tf`)**
   - `vnet-lb-nat-lab` (`10.40.0.0/16`)
   - `snet-nva-internal` (`10.40.1.0/24`) with `default_outbound_access_enabled = false`
   - `snet-workload-private` (`10.40.2.0/24`) with `default_outbound_access_enabled = false`
2. **Internal Standard Load Balancer + HA Ports Rule (`enable_load_balancer = true`)**
   - `azurerm_lb.internal_nva`: Standard SKU, static private frontend `10.40.1.10`, zone-redundant (`zones = ["1", "2", "3"]`)
   - `azurerm_lb_backend_address_pool.nva`: backend pool ready for active-active NVA NICs
   - `azurerm_lb_probe.nva_health`: TCP probe on port `8080`, 5-second interval, 2-probe threshold
   - `azurerm_lb_rule.ha_ports`: `protocol = "All"`, `frontend_port = 0`, `backend_port = 0`, `floating_ip_enabled = false`, `tcp_reset_enabled = true`, `idle_timeout_in_minutes = 4`
3. **Azure NAT Gateway + Public IP Prefix (`enable_nat_gateway = true`)**
   - `azurerm_public_ip_prefix.nat`: contiguous IPv4 prefix (default `/30` = 4 IPs, supports up to `/28` = 16 IPs) matching NAT Gateway SKU (`Standard` or `StandardV2`)
   - `azurerm_nat_gateway.outbound`: configurable `Standard` (zonal) or `StandardV2` (zone-redundant; omits `zones` per provider docs), default 4-minute TCP idle timeout
   - `azurerm_nat_gateway_public_ip_prefix_association.outbound`: attaches the prefix to the NAT Gateway
   - `azurerm_subnet_nat_gateway_association.workload`: binds the NAT Gateway to `snet-workload-private` as its default internet next hop

---

## Usage (Zero-Cost Dry Run)

```bash
cp terraform.tfvars.example terraform.tfvars
terraform init
terraform validate
terraform plan
```

With the default `terraform.tfvars`, verify the plan creates **no** `azurerm_lb`, `azurerm_nat_gateway`, or `azurerm_public_ip_prefix` resources.

### Optional Paid Opt-In Test

To inspect or deploy the paid skeletons temporarily:

```bash
terraform plan -var="enable_load_balancer=true" -var="enable_nat_gateway=true"
# Only if you intend to test live and pay hourly charges:
# terraform apply -var="enable_load_balancer=true" -var="enable_nat_gateway=true"
```

---

## Destroy & Cleanup Guidance (Same-Day Teardown)

Never leave NAT Gateways, Standard Load Balancers with active rules, or Public IP Prefixes running after lab testing.

```bash
# 1. Destroy all Terraform-managed resources
terraform destroy

# 2. Verify zero billable resources remain in the resource group
az network lb list -g rg-az-lb-nat-lab -o table
az network nat gateway list -g rg-az-lb-nat-lab -o table
az network public-ip prefix list -g rg-az-lb-nat-lab -o table

# 3. Optional safety check: confirm the lab resource group is gone
az group exists --name rg-az-lb-nat-lab
```

Keep `.terraform/`, `*.tfstate*`, and local `terraform.tfvars` out of version control (enforced by `.gitignore`).
