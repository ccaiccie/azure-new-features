# Azure CNI Overlay for AKS — Safe Companion Lab

This lab accompanies the official-docs technical lesson **Azure CNI Overlay for AKS: Pod IPs, Routing, and IP Planning**.

## Cost and Safety Notice

- **Zero billable resources by default:** All `enable_*` flags in `variables.tf` (`enable_vnet`, `enable_nat_gateway`, `enable_udr`, `enable_aks_overlay`) default to `false`.
- Running `terraform init -backend=false`, `terraform validate`, or `terraform apply` with default variables creates **no Azure resources** and incurs **no charges**.
- `cli-walkthrough.sh` defaults to `EXECUTE=0` (dry-run mode) and only prints commands.
- If you later opt in to deploy real Azure resources on your own subscription, you are responsible for any Azure charges and should delete the resource group when finished.

## IP Address Plan (Non-Overlapping, Official Docs Compliant)

| Component | Default CIDR / IP | Notes |
| --- | --- | --- |
| BYO VNet | `10.224.0.0/16` | Avoids all 4 AKS reserved ranges |
| Primary Node Subnet | `10.224.0.0/24` | Nodes only (251 usable IPs; 5 reserved by Azure) |
| Secondary Pool Subnet | `10.224.1.0/24` | Optional dedicated node pool subnet |
| Overlay Pod CIDR | `192.168.0.0/16` | 256 `/24` node slices; up to 250 pods/node default |
| Kubernetes Service CIDR | `10.0.0.0/16` | Smaller than `/12`; reusable across clusters |
| Kubernetes DNS Service IP | `10.0.0.10` | Inside Service CIDR; never the first IP |

AKS reserved CIDR ranges avoided: `169.254.0.0/16`, `192.0.2.0/24`, `172.30.0.0/16`, `172.31.0.0/16`.

## Local Validation (No Azure Credentials Required)

```bash
cd lab
terraform fmt -check
terraform init -backend=false
terraform validate
bash cli-walkthrough.sh
```

## Official Microsoft Learn References

- AKS networking concepts: https://learn.microsoft.com/en-us/azure/aks/concepts-network
- Azure CNI Overlay: https://learn.microsoft.com/en-us/azure/aks/azure-cni-overlay
- CNI networking overview: https://learn.microsoft.com/en-us/azure/aks/concepts-network-cni-overview
- IP address planning: https://learn.microsoft.com/en-us/azure/aks/concepts-network-ip-address-planning
- Configure kubenet (contrast): https://learn.microsoft.com/en-us/azure/aks/configure-kubenet
- Configure Azure CNI dynamic IP allocation (contrast): https://learn.microsoft.com/en-us/azure/aks/configure-azure-cni-dynamic-ip-allocation
- Azure CNI Powered by Cilium (contrast): https://learn.microsoft.com/en-us/azure/aks/azure-cni-powered-by-cilium
- Outbound types: https://learn.microsoft.com/en-us/azure/aks/egress-outboundtype
- Egress with a UDR: https://learn.microsoft.com/en-us/azure/aks/egress-udr
- AKS and NAT Gateway: https://learn.microsoft.com/en-us/azure/aks/nat-gateway
- Limit egress traffic: https://learn.microsoft.com/en-us/azure/aks/limit-egress-traffic
- Network policies: https://learn.microsoft.com/en-us/azure/aks/use-network-policies
