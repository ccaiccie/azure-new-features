# Azure App Service Regional VNet Integration Lab

Safe-by-default Terraform and Azure CLI lab demonstrating official Azure App Service regional virtual network integration, outbound routing controls, and optional Azure NAT Gateway integration.

## Cost and Safety Notice

All `enable_*` variables in this Terraform configuration default to `false`. Running `terraform plan` or `terraform apply` with default settings creates **zero billable Azure resources**. In `cli-walkthrough.sh`, `EXECUTE=0` is the default so every Azure CLI command is printed in dry-run mode without modifying your subscription.

If you opt in to creating resources in your own Azure subscription:
- Virtual network integration itself has no extra charge beyond the App Service plan pricing tier (per the official docs).
- Billable resources if enabled include the App Service plan (`enable_app_service`), and optionally the Standard Public IP and Azure NAT Gateway (`enable_nat_gateway`).
- Remember to disconnect virtual network integration before deleting the virtual network or subnet, and destroy all lab resources when finished.

## Architecture Overview

- **Virtual Network (`10.220.0.0/16`)**: Chosen to avoid overlapping the documented Windows App Service worker infrastructure ranges (`10.10.x`, `10.20.x`, `10.70.x`, `10.90.x`, `10.150.x`, `10.160.x`, `10.190.x`, `10.200.x`).
- **Integration Subnet (`10.220.1.0/26`)**: Dedicated subnet delegated to `Microsoft.Web/serverFarms`. Sized as `/26` (64 addresses; 5 reserved by Azure, 59 usable) to accommodate scaling, platform upgrades, and optional Multi-Plan Subnet Join (MPSJ).
- **App Service Plan & Linux Web App**: Uses a supported dedicated compute tier (default `B1` for lab cost control; supports `B1`–`B3`, `S1`–`S3`, `P0v3`–`P3v3`, `P0v4`–`P3v4`, etc.) with `virtual_network_subnet_id` and `vnet_route_all_enabled` configured when enabled.
- **Optional NAT Gateway**: When `enable_nat_gateway = true`, creates a static Standard Public IP and Azure NAT Gateway associated with the integration subnet for a predictable outbound public IP and SNAT port scaling.

## Quick Verification (Zero Cost)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Optional Deployment (Opt-In Only)

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set the `enable_*` flags you want to test to `true` and set a globally unique `app_name`.
3. Authenticate with `az login` and run `terraform init`, `terraform plan`, and `terraform apply`.
4. Clean up with `terraform destroy` when done.

## Official Microsoft Learn References

- Regional virtual network integration: https://learn.microsoft.com/en-us/azure/app-service/overview-vnet-integration
- App Service integration with Azure virtual networks: https://learn.microsoft.com/en-us/azure/app-service/web-sites-integrate-with-vnet
- Configure virtual network integration routing: https://learn.microsoft.com/en-us/azure/app-service/configure-vnet-integration-routing
- App Service networking features: https://learn.microsoft.com/en-us/azure/app-service/networking-features
- Use Private Endpoints for Apps (contrast): https://learn.microsoft.com/en-us/azure/app-service/overview-private-endpoint
- Configure Azure NAT Gateway Integration: https://learn.microsoft.com/en-us/azure/app-service/overview-nat-gateway-integration
- App Service Environment Overview (contrast): https://learn.microsoft.com/en-us/azure/app-service/environment/network-info
