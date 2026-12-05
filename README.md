# Azure new features — Terraform practice labs

Companion Terraform labs for the [Azure new features](https://www.youtube.com/playlist?list=PLG_D4OGqLpRE) YouTube playlist from the Network Technician channel.

Each video has its own folder. Copy `terraform.tfvars.example` to `terraform.tfvars`, fill in your values, then run `terraform init`, `terraform plan`, and `terraform apply` from that folder. Destroy the lab when you are finished.

## Labs

| Folder | Lesson | Video |
| --- | --- | --- |
| [2026-11-13-aks-networking](./2026-11-13-aks-networking) | What's new in AKS networking | [YouTube](https://youtu.be/vS350HXXmzw) |
| [2026-11-13-frontdoor-auth](./2026-11-13-frontdoor-auth) | Client authentication at the Azure Front Door edge (mTLS and JWT) | [YouTube](https://youtu.be/ID69JMBDR9o) |
| [2026-11-13-routeserver-dualstack](./2026-11-13-routeserver-dualstack) | Azure Route Server IPv4/IPv6 dual-stack (preview) | [YouTube](https://youtu.be/NUKO-59xYtk) |
| [2026-11-14-appgw-advanced-routing](./2026-11-14-appgw-advanced-routing) | Application Gateway advanced routing rules and load balancing (preview) | [YouTube](https://youtu.be/QrIyTEzbyN8) |
| [2026-11-14-private-link](./2026-11-14-private-link) | Azure Private Link, private endpoints, and DNS | [YouTube](https://youtu.be/6RWmwXdIuGI) |
| [2026-11-15-vwan-routing-intent](./2026-11-15-vwan-routing-intent) | Virtual WAN routing intent: inspect private and internet traffic | |
| [2026-11-16-avnm-security-admin-rules](./2026-11-16-avnm-security-admin-rules) | Azure Virtual Network Manager security admin rules | Upload pending |
| [2026-11-16-arm-mcp-server](./2026-11-16-arm-mcp-server) | ARM MCP at Ignite 2026: query, plan, act and verify an NSG change | Upload pending |
| [2026-11-17-vnet-encryption](./2026-11-17-vnet-encryption) | Azure Virtual Network encryption: DTLS between VMs, limits and proof | Upload pending |
| [2026-11-18-network-security-perimeter](./2026-11-18-network-security-perimeter) | Azure Network Security Perimeter: one boundary for PaaS, Transition to Enforced | [YouTube](https://youtu.be/U4w3WjmW8aI) |
| [2026-11-18-adaptive-virtual-patching](./2026-11-18-adaptive-virtual-patching) | Azure Adaptive Virtual Patching: an AI shield between disclosure and the patch | [YouTube](https://youtu.be/zEF1BSAZZik) |
| [2026-11-19-dns-security-policy](./2026-11-19-dns-security-policy) | Azure DNS security policy: block, allow and alert on DNS at the VNet | Upload pending |
| [2026-11-19-firewall-ai-security](./2026-11-19-firewall-ai-security) | AI Security add-on for Azure Firewall Premium (public preview) | Upload pending |
| [2026-11-20-firewall-explicit-proxy](./2026-11-20-firewall-explicit-proxy) | Azure Firewall explicit proxy: send web traffic to the firewall as a proxy (manual setting or PAC file) | Upload pending |
| [2026-11-20-ddos-peacetime-telemetry](./2026-11-20-ddos-peacetime-telemetry) | Azure DDoS Protection peacetime telemetry (public preview) | Upload pending |
| [2026-11-20-azure-infrastructure-agentic-ai](./2026-11-20-azure-infrastructure-agentic-ai) | Azure infrastructure for agentic AI (preview) | [YouTube](https://youtu.be/OS1n6_3WBwM) |
| [2026-11-21-appgw-confidential-compute](./2026-11-21-appgw-confidential-compute) | Application Gateway Confidential Compute (public preview) | [YouTube](https://youtu.be/oQwGvefUe2g) |
| [2026-11-21-azure-firewall-containers](./2026-11-21-azure-firewall-containers) | Azure Firewall for Containers (public preview) | [YouTube](https://youtu.be/rUCq5KKzuPc) |
| [2026-11-21-azure-ddos-network-protection](./2026-11-21-azure-ddos-network-protection) | Azure DDoS Network Protection: architecture, telemetry, and defense-in-depth | [YouTube](https://youtu.be/KsGoardBEZE) |
| [2026-11-22-logic-apps-msmq-sql-hybrid](./2026-11-22-logic-apps-msmq-sql-hybrid) | Azure Logic Apps: MSMQ built-in connector (public preview) and SQL as a storage provider for Hybrid Logic Apps (GA) | [YouTube](https://youtu.be/0eta7gikCj4) |
| [2026-11-25-azfw-wildcard-fqdn-network-rules](./2026-11-25-azfw-wildcard-fqdn-network-rules) | Azure Firewall Wildcard FQDNs in Network Rules (GA) | [YouTube](https://youtu.be/cBGbX2D_4cE) |
| [2026-11-25-ai-foundry-agent-egress](./2026-11-25-ai-foundry-agent-egress) | Microsoft Foundry Agent Service egress: managed VNet, private endpoints, and firewall FQDN control | Upload pending |
| [2026-11-25-vnet-flow-logs-traffic-analytics](./2026-11-25-vnet-flow-logs-traffic-analytics) | Azure Virtual Network flow logs and Traffic Analytics: migrate off retiring NSG flow logs | Upload pending |
| [2026-11-26-entra-private-access-gsa](./2026-11-26-entra-private-access-gsa) | Microsoft Entra Private Access deep dive (Global Secure Access): connector, Quick Access, Conditional Access | Upload pending |
| [2026-11-26-azfw-premium-idps-threat-intel](./2026-11-26-azfw-premium-idps-threat-intel) | Azure Firewall Premium IDPS and threat intelligence-based filtering | Upload pending |
| [2026-11-26-front-door-waf-private-link](./2026-11-26-front-door-waf-private-link) | Azure Front Door WAF with Private Link origins | Upload pending |
| [2026-11-26-avnm-connectivity-hub-spoke-mesh](./2026-11-26-avnm-connectivity-hub-spoke-mesh) | Azure Virtual Network Manager connectivity: hub-and-spoke and mesh | Upload pending |
| [2026-11-26-azure-udr-ecmp-next-hops](./2026-11-26-azure-udr-ecmp-next-hops) | Azure ECMP next hops for VNet user-defined routes (public preview) | Upload pending |
| [2026-11-26-azure-ddos-ip-vs-network-protection](./2026-11-26-azure-ddos-ip-vs-network-protection) | Azure DDoS IP Protection versus DDoS Network Protection | Upload pending |
| [2026-11-26-azure-apim-networking](./2026-11-26-azure-apim-networking) | Azure API Management networking: VNet injection, Application Gateway, and Private Link | Upload pending |
| [2026-11-26-azure-app-gateway-for-containers](./2026-11-26-azure-app-gateway-for-containers) | Azure Application Gateway for Containers: ALB Controller, Gateway API, and HTTPRoute | Upload pending |
| [2026-11-26-azure-vpn-gateway-nat-ipsec](./2026-11-26-azure-vpn-gateway-nat-ipsec) | Azure VPN Gateway NAT and custom IPsec/IKE policy for overlapping CIDRs | Upload pending |
| [2026-11-27-azure-network-watcher-packet-capture-insights](./2026-11-27-azure-network-watcher-packet-capture-insights) | Azure Network Watcher packet capture insights (preview): NWPacketCapture KQL tables, toolkit placement, and Terraform lab | Upload pending |
| [2026-11-27-azure-apim-networking-v2](./2026-11-27-azure-apim-networking-v2) | Azure API Management networking v2: why VNet injection, Application Gateway, and Private Link (purpose-first explanation) | Upload pending |
| [2026-11-27-azure-nat-gateway-standardv2](./2026-11-27-azure-nat-gateway-standardv2) | Azure NAT Gateway StandardV2: zone redundancy, IPv6, NAT64 with DNS64, flow logs and a Terraform lab | Upload pending |
| [2026-11-28-azure-defender-cloud-network-security](./2026-11-28-azure-defender-cloud-network-security) | Microsoft Defender for Cloud network security: internet exposure analysis, attack paths, Trusted Exposure (preview) and a Terraform lab with Defender plans off by default | [YouTube](https://youtu.be/Fga0AO_xdow) |
| [2026-11-28-azure-appgw-waf-rate-limit-js-challenge](./2026-11-28-azure-appgw-waf-rate-limit-js-challenge) | Azure Application Gateway WAF: rate limit custom rules, JavaScript challenge (preview) and bot protection, with an opt-in Terraform lab | Upload pending |
| [2026-11-28-azure-dns-private-resolver](./2026-11-28-azure-dns-private-resolver) | Azure DNS Private Resolver: endpoints, rulesets, official limits, and an opt-in Terraform lab | Upload pending |
| [2026-11-28-azure-bastion-skus](./2026-11-28-azure-bastion-skus) | Azure Bastion SKUs: Developer, Basic, Standard, and Premium, official limits, pricing, and an opt-in Terraform lab | Upload pending |
| [2026-11-28-azure-firewall-policy-analytics](2026-11-28-azure-firewall-policy-analytics) | Azure Firewall Policy Analytics: Rule Analytics, Traffic Flows, Pricing and Safe Terraform Lab | Upload pending |
| [2026-11-28-azure-private-subnets](./2026-11-28-azure-private-subnets) | Azure private subnets and default outbound access retirement: portal versus Terraform defaults, and an opt-in lab | Upload pending |
| [2026-11-28-azure-app-gateway-mtls](./2026-11-28-azure-app-gateway-mtls) | Azure Application Gateway mutual TLS: Strict and Passthrough modes, SSL profiles, official limits, pricing, and an opt-in Terraform lab | Upload pending |
| [2026-11-29-azure-app-gateway-private-link](./2026-11-29-azure-app-gateway-private-link) | Azure Application Gateway Private Link Explained: Architecture, Limits, Pricing and Lab | Upload pending |
| [2026-11-29-azure-service-endpoint-policies](./2026-11-29-azure-service-endpoint-policies) | Azure Virtual Network Service Endpoint Policies Explained (Storage Allow-Lists and Terraform Lab) | Upload pending |
| [2026-11-29-azure-custom-ip-prefix](./2026-11-29-azure-custom-ip-prefix) | Azure Custom IP Address Prefixes (BYOIP): Onboarding, Models, Limits, Pricing and Safe Lab | Upload pending |
| [2026-11-29-azure-lb-ha-ports](./2026-11-29-azure-lb-ha-ports) | Azure Load Balancer HA Ports Explained: All Ports, 5-Tuple Hashing, Floating IP and Terraform Lab | Upload pending |
| [2026-11-29-azure-vnet-tap](./2026-11-29-azure-vnet-tap) | Azure Virtual Network TAP Explained: Packet Mirroring, VXLAN, Limits, Pricing & Safe Terraform Lab | Upload pending |
| [2026-11-29-azure-application-security-groups](./2026-11-29-azure-application-security-groups) | Azure Application Security Groups (ASGs): role-based NSG rules, official limits, pricing, and a safe-by-default Terraform lab | Upload pending |
| [2026-11-29-azure-cross-region-load-balancer](./2026-11-29-azure-cross-region-load-balancer) | Azure Cross-region Load Balancer (Global Tier): Architecture, Failover & Lab | Upload pending |
| [2026-11-29-azure-expressroute-metro](./2026-11-29-azure-expressroute-metro) | Azure ExpressRoute Metro: High Resiliency, Direct Metro, Migration & Safe Terraform Lab | Upload pending |
| [2026-11-29-azure-connection-monitor](./2026-11-29-azure-connection-monitor) | Azure Network Watcher Connection Monitor: Topology, KQL, Alerts and Terraform Lab | [YouTube](https://youtu.be/4R4zODRhTRA) |
| [2026-11-29-azure-avnm-routing-configurations](./2026-11-29-azure-avnm-routing-configurations) | Azure Virtual Network Manager Routing Configurations: Centralized UDRs, Usage Modes & Safe Lab | [YouTube](https://youtu.be/JivpNQ86rP4) |
| [2026-11-29-azure-avnm-ipam](./2026-11-29-azure-avnm-ipam) | Azure Virtual Network Manager IPAM: Pools, Static CIDRs, Allocations & Safe Lab | [YouTube](https://youtu.be/38yrtTmlqcQ) |
| [2026-11-29-azure-firewall-snat-private-ranges](./2026-11-29-azure-firewall-snat-private-ranges) | Azure Firewall SNAT Private Ranges: RFC 1918 Defaults, Overrides, Auto-Learn & Safe Lab | [YouTube](https://youtu.be/RvTVvwt2t2U) |
| [2026-11-30-azure-firewall-structured-logs](./2026-11-30-azure-firewall-structured-logs) | Azure Firewall Structured Logs: Resource-Specific Tables, KQL & Safe Lab | [YouTube](https://youtu.be/qhmI2sqz9pE) |
| [2026-11-30-azure-routing-preference](./2026-11-30-azure-routing-preference) | Azure Routing Preference: Microsoft Network vs Internet for Public IPs & Safe Lab | [YouTube](https://youtu.be/dm-3lbWeqTk) |
| [2026-11-30-azure-public-ip-prefix](./2026-11-30-azure-public-ip-prefix) | Azure Public IP Prefixes: Contiguous Standard IPs, Sizes and Safe Lab | [YouTube](https://youtu.be/wkUqfwjh2Zw) |
| [2026-11-30-azure-accelerated-networking](./2026-11-30-azure-accelerated-networking) | Azure Accelerated Networking: SR-IOV NICs, Latency, Limits and Safe Lab | [YouTube](https://youtu.be/a2qIMNSONWI) |
| [2026-11-30-azure-pe-network-policies](./2026-11-30-azure-pe-network-policies) | Azure Private Endpoint Network Policies: NSG, UDR, and Safe Lab | [YouTube](https://youtu.be/bDdtZ6v48_Q) |
| [2026-11-30-azure-pe-dns-zone-groups](./2026-11-30-azure-pe-dns-zone-groups) | Azure Private Endpoint DNS Zone Groups: Name Resolution and Safe Lab | [YouTube](https://youtu.be/intPBjuJCiU) |
| [2026-11-30-azure-private-dns-vnet-links](./2026-11-30-azure-private-dns-vnet-links) | Azure Private DNS Virtual Network Links: Auto-Registration and Safe Lab | |
| [2026-12-01-azure-peering-service](./2026-12-01-azure-peering-service) | Azure Peering Service: Partner Connectivity, Metrics and Safe Lab | |
| [2026-12-01-azure-storage-ipv6](./2026-12-01-azure-storage-ipv6) | IPv6 Support for Azure Storage: Native Endpoints, Firewall and Safe Lab | |
| [2026-12-01-azure-dns-dnssec](./2026-12-01-azure-dns-dnssec) | Azure Public DNS DNSSEC: Zone Signing, DS Records and Safe Lab | |
| [2026-12-01-azure-dns-alias-records](./2026-12-01-azure-dns-alias-records) | Azure DNS Alias Records: Apex Targets, Resource Pointers and Lab | |
| [2026-12-01-azure-lb-insights](./2026-12-01-azure-lb-insights) | Azure Load Balancer Insights: Metrics, Health Signals and Safe Lab | |
| [2026-12-01-azure-bastion-shareable-links](./2026-12-01-azure-bastion-shareable-links) | Azure Bastion Shareable Links: Guest Access, Limits and Safe Lab | |
| [2026-12-01-azure-expressroute-vnet-gateways](./2026-12-01-azure-expressroute-vnet-gateways) | ExpressRoute Virtual Network Gateways: SKUs, Limits and Safe Lab | |
| [2026-12-01-azure-lb-tcp-reset-idle-timeout](./2026-12-01-azure-lb-tcp-reset-idle-timeout) | Azure Load Balancer TCP Reset and Idle Timeout: Limits and Safe Lab | |
| [2026-12-01-azure-lb-inbound-nat-rules](./2026-12-01-azure-lb-inbound-nat-rules) | Azure Load Balancer Inbound NAT Rules: Ports, Mapping and Safe Lab | |
| [2026-12-01-azure-ip-flow-verify](./2026-12-01-azure-ip-flow-verify) | Network Watcher IP Flow Verify: NSG Tests and Safe Lab | |
| [2026-12-01-azure-lb-outbound-rules](./2026-12-01-azure-lb-outbound-rules) | Azure Load Balancer Outbound Rules: SNAT Ports and Safe Lab | |
| [2026-12-01-azure-lb-health-probes](./2026-12-01-azure-lb-health-probes) | Azure Load Balancer Health Probes: Protocols, Ports and Safe Lab | |
| [2026-12-02-azure-appgw-health-probes](./2026-12-02-azure-appgw-health-probes) | Azure Application Gateway Health Probes: Protocols, Ports and Safe Lab | |
| [2026-12-02-azure-appgw-rewrites](./2026-12-02-azure-appgw-rewrites) | Azure Application Gateway Rewrites: Headers, URLs and Safe Lab | |
| [2026-12-02-azure-bastion-native-client](./2026-12-02-azure-bastion-native-client) | Azure Bastion Native Client: CLI, Tunnel and Safe Lab | |
| [2026-12-02-azure-nw-next-hop](./2026-12-02-azure-nw-next-hop) | Azure Network Watcher Next Hop: Routes and Safe Lab | |
| [2026-12-03-azure-route-filters](./2026-12-03-azure-route-filters) | Azure ExpressRoute Route Filters: Microsoft Peering and Safe Lab | |
| [2026-12-03-azure-vnet-routing-appliance-shared-capacity](./2026-12-03-azure-vnet-routing-appliance-shared-capacity) | Azure VNet Routing Appliance Shared Capacity & Safe Lab | |
| [2026-12-03-azure-aks-cni-overlay](./2026-12-03-azure-aks-cni-overlay) | Azure CNI Overlay for AKS: Pod IPs, Routing, and IP Planning | |
| [2026-12-03-azure-vnet-encryption](./2026-12-03-azure-vnet-encryption) | Azure Virtual Network Encryption: VM-to-VM Traffic and Safe Lab | |
| [2026-12-03-azure-container-apps-networking](./2026-12-03-azure-container-apps-networking) | Azure Container Apps Networking: Custom VNet and Safe Lab | |
| [2026-12-03-azure-appgw-private-deployment](./2026-12-03-azure-appgw-private-deployment) | Azure Application Gateway Private Deployment and Safe Lab | |
| [2026-12-04-azure-ipv6-only-vnet-peering](./2026-12-04-azure-ipv6-only-vnet-peering) | Azure IPv6-Only VNet Peering (Preview): Overlap and Safe Lab | |
| [2026-12-04-azure-firewall-web-categories](./2026-12-04-azure-firewall-web-categories) | Azure Firewall Web Categories: Standard vs Premium and Safe Lab | |
| [2026-12-04-azure-firewall-policy-hierarchy](./2026-12-04-azure-firewall-policy-hierarchy) | Azure Firewall Policy Hierarchy: Parent, Child, and Safe Lab | |
| [2026-12-04-azure-waf-exclusions-tuning](./2026-12-04-azure-waf-exclusions-tuning) | Azure WAF Exclusions and Tuning: Anomaly Scoring, False Positives and Safe Lab | |
| [2026-12-04-azure-firewall-dnat-rules](./2026-12-04-azure-firewall-dnat-rules) | Azure Firewall DNAT Rules: Publish Private Services, Translated Addresses and Safe Lab | |
| [2026-12-04-azure-firewall-ip-groups](./2026-12-04-azure-firewall-ip-groups) | Azure Firewall IP Groups: Reusable Address Sets, Limits and Safe Lab | |
| [2026-12-04-azure-nsg-security-rules](./2026-12-04-azure-nsg-security-rules) | Azure Network Security Groups: Rule Priority, Default Rules, Service Tags and Safe Lab | |
