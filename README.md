# netBridge – Azure Infrastructure Automation

**Infrastructure as Code | Microsoft Azure | Terraform | Hybrid Networking**

## Project Overview

netBridge is an Azure infrastructure automation project built using below Declarative Scripting IaC -
* Terraform
* Azure Resource Manager (ARM) Templates

to provision and manage a segmented cloud environment with private networking, Windows workloads, hybrid connectivity and secure storage access.

The project focuses on reusable infrastructure provisioning, network isolation, workload availability, and integrating Azure resources with an existing VPN-connected environment.

## Project Plan

<img width="1855" height="1545" alt="image" src="https://github.com/user-attachments/assets/0f0539ca-8bf4-4c5f-9f15-5d88db8d61fb" />

Details provided over [architecture.md](https://github.com/prak96/netbridge/blob/features/side/docs/architecture.md)

## Key Implementations

- **Network Architecture:** Designed workload and VPN virtual networks with environment-specific subnet segmentation.
- **Network Security:** Implemented Network Security Groups (NSGs) and subnet-level traffic controls.
- **Compute Infrastructure:** Automated Windows Server VM provisioning with configurable compute and OS disk resources.
- **Load Balancing:** Designed a Standard Internal Load Balancer for distributing traffic across workload instances.
- **Hybrid Connectivity:** Configured VNet peering and explored gateway transit and on-premises routing integration.
- **Private Connectivity:** Implemented the design for Azure Blob Storage Private Endpoint and Private DNS integration.
- **Terraform Automation:** Used variables, `count`, resource dependencies and reusable configurations for infrastructure provisioning.
- **Environment Isolation:** Explored Terraform workspaces for managing separate FREE and PAID Azure subscriptions.

## Technology Stack

| Category | Technologies |
|---|---|
| Cloud Platform | Microsoft Azure |
| IaC | Terraform 1.9.x |
| Provider | AzureRM 5.x |
| Networking | VNet, Subnets, NSGs, VNet Peering |
| Connectivity | VPN Gateway Integration, UDR |
| Compute | Windows Server 2022 |
| Load Balancing | Azure Standard Internal Load Balancer |
| Storage | Azure Blob Storage, Private Endpoint |
| DNS | Azure Private DNS |
| Active Directory Domain Services | Routing & Remote Access |


## Engineering Challenges & Learnings

- Troubleshooting Terraform backend initialization and state isolation.
- Resolving Azure tenant, subscription and service principal authentication issues.
- Calculating and validating subnet CIDRs using Terraform `cidrsubnet()`.
- Managing resource dependencies and `count`-based resource references.
- Understanding VNet gateway transit, routing and hybrid connectivity requirements.
- Evaluating resource replacement risks during VM and OS disk configuration changes.

## Repository Structure

```text
netbridge/
├── netBridge.png
├── .gitignore
├── README.md
├── netbridge-terraform-scripts/
│   ├── Terraform configuration files
│   ├── Variables and provider configuration
│   ├── Networking and VPN configuration
│   ├── Compute and load-balancer configuration
│   └── Storage configuration
├── netbridge-arm-scripts/
│   ├── AzuriteConfig
│   ├── __azurite_db_table__.json
│   ├── netbridge.json
│   ├── netbridge.parameter.json
│   ├── vpntest.parameters.json
│   └── vpnTest.json
└── docs/
    ├── architecture.md
    ├── network-design.md
    ├── deployment.md
    ├── troubleshooting.md
    ├── security.md
    └── validation-and-testing.md
```

*See the repository for the actual implementation and documentation layout.*

## Project Focus

This project demonstrates practical experience in Azure infrastructure provisioning, Terraform automation, network architecture, hybrid connectivity concepts and infrastructure troubleshooting.

**GitHub Repository:** https://github.com/prak96/netbridge

---

*Note: Deployment and end-to-end validation status should be assessed against the current Terraform configuration and Azure environment. Design explorations and troubleshooting exercises are not presented as independently verified production deployments.*
