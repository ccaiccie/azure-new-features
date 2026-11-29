# Azure Load Balancer HA Ports — Safe-by-Default Terraform & Azure CLI Lab

This lab demonstrates how to deploy an **internal Azure Standard Load Balancer** configured with a **High Availability (HA) Ports** rule (`protocol = "All"`, `frontend_port = 0`, `backend_port = 0`) using Terraform (`azurerm` provider ~> 4.0) or the Azure CLI.

Intended repository location:
`https://github.com/ccaiccie/azure-new-features/tree/main/2026-11-29-azure-lb-ha-ports`

## Cost Warning & Safe-by-Default Design

Azure Standard Load Balancer bills hourly once at least one load-balancing or outbound rule is configured, plus a per-GB data-processing charge. Check the official [Azure Load Balancer pricing page](https://azure.microsoft.com/en-us/pricing/details/load-balancer/) for current regional rates before deploying.

To protect your subscription, **both safety flags default to `false`** in `variables.tf`:

- `enable_load_balancer = false`
- `enable_ha_ports = false`

Running `terraform plan` or `terraform apply` with defaults creates **zero Azure resources** and incurs **$0.00**.

## Prerequisites

- Terraform `>= 1.5.0`
- Azure CLI (`az login` with an active subscription if you choose to deploy)

## Terraform Walkthrough

1. Initialize and verify the safe default plan (0 resources to add):

   ```bash
   cd lab
   terraform init
   terraform plan
   ```

2. To opt in to deploying the internal Standard Load Balancer and HA Ports rule, copy the example variables file and enable the flags:

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

   Edit `terraform.tfvars` and set:

   ```hcl
   enable_load_balancer = true
   enable_ha_ports      = true
   enable_floating_ip   = true
   ```

   > Note: Never commit `terraform.tfvars`, `.terraform/`, or `*.tfstate` files. They are excluded in `.gitignore`.

3. Review the plan and apply:

   ```bash
   terraform plan
   terraform apply
   ```

4. Inspect the outputs (`load_balancer_private_ip`, `backend_pool_id`, `ha_ports_rule_id`):

   ```bash
   terraform output
   ```

## Azure CLI Rollout & Verification

A complete step-by-step Azure CLI script is provided in `cli/rollout-and-teardown.sh`. It performs:

1. Resource group, VNet (`10.20.0.0/16`), and NVA subnet (`10.20.1.0/24`) creation.
2. Internal Standard Load Balancer creation (`--sku Standard`, static private IP `10.20.1.10`).
3. Health probe creation (`Tcp` port `8080`).
4. HA Ports rule creation (`--protocol All --frontend-port 0 --backend-port 0 --enable-floating-ip true`).
5. Verification with `az network lb show` and `az network lb rule list`.

## Destroy & Cleanup Guidance

Always tear down lab resources immediately after testing to avoid ongoing charges.

- **Terraform cleanup:**

  ```bash
  terraform destroy
  ```

  Confirm that Terraform reports all resources destroyed, or reset `enable_load_balancer = false` and `enable_ha_ports = false` in `terraform.tfvars` and run `terraform apply`.

- **Azure CLI cleanup:**

  ```bash
  az group delete --name nt-haports-cli-rg --yes --no-wait
  ```

## Official Documentation

- [High availability ports overview](https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-ha-ports-overview)
- [Azure Load Balancer components](https://learn.microsoft.com/en-us/azure/load-balancer/components)
- [Multiple frontends / Floating IP](https://learn.microsoft.com/en-us/azure/load-balancer/load-balancer-floating-ip)
- [Manage rules for Azure Load Balancer](https://learn.microsoft.com/en-us/azure/load-balancer/manage-rules-how-to)
- [Azure Load Balancer pricing](https://azure.microsoft.com/en-us/pricing/details/load-balancer/)
- [Terraform azurerm_lb_rule documentation](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/lb_rule)
