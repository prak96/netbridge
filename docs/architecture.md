# Architecture – netBridge

## 1. Overview

netBridge is an Azure infrastructure automation project built using Terraform. It focuses on deploying a segmented workload environment, integrating with an existing VPN-connected network, and enabling private access to Azure Storage.

The architecture is designed around modular infrastructure components, controlled network communication and reusable Terraform configurations.

<img width="1849" height="1540" alt="image" src="https://github.com/user-attachments/assets/a283bd00-b119-418e-b063-f23c2d1d4419" />




## 2. Architecture Components

| Component | Purpose |
|---|---|
| Workload VNet | Hosts application and administrative workloads |
| VPN VNet | Provides connectivity to an existing VPN-enabled network |
| Subnets | Segregate workloads into separate environments |
| NSGs | Control inbound and outbound network traffic |
| Windows VMs | Host workload services |
| Internal Load Balancer | Distributes traffic across backend instances |
| Route Tables | Direct on-premises traffic through the virtual network gateway |
| Private Endpoint | Provides private connectivity to Blob Storage |
| Private DNS | Resolves storage service names to private endpoint addresses |

## 3. Network Architecture

The project uses two primary virtual networks:

| Virtual Network | Address Space | Purpose |
|---|---|---|
| Workload VNet | `172.27.0.0/16` | Azure workload infrastructure |
| VPN VNet | `192.168.0.0/16` | Existing VPN-connected network |

The workload VNet is segmented into environment-specific subnets. Each subnet has an associated Network Security Group to control permitted communication.

## 4. Compute Architecture

The workload design uses Windows Server 2022 virtual machines.

Key design elements:

- Environment-based VM provisioning.
- Dedicated network interfaces.
- Static private IP configuration where required.
- Availability-set-based workload grouping.
- Standard Internal Load Balancer for private traffic distribution.

The intended compute pattern includes two VM instances per environment subnet. Actual deployed counts and availability-set membership should be verified against the active Terraform configuration.

## 5. Hybrid Network Connectivity

The workload VNet is designed to communicate with an existing VPN VNet through VNet peering.

Gateway transit and remote gateway settings allow the workload network to use the existing virtual network gateway, subject to the required Azure and on-premises routing configuration.

User-defined routes direct configured on-premises prefixes towards the `VirtualNetworkGateway` next hop.

## 6. Private Storage Connectivity

Azure Blob Storage is designed to be accessed through:

- Azure Private Endpoint.
- Dedicated private endpoint subnet.
- Private DNS Zone: `privatelink.blob.core.windows.net`.
- Virtual Network DNS link.
- Private DNS Zone Group.

This enables workloads to resolve the Blob service hostname to its private endpoint address when DNS integration is correctly configured.

## 7. Infrastructure Provisioning Flow

```text
Terraform Configuration
        |
        v
Azure Provider Authentication
        |
        v
Virtual Network & Subnet Provisioning
        |
        v
NSG & Route Table Configuration
        |
        v
VM & Load Balancer Provisioning
        |
        v
VNet Peering & Gateway Routing
        |
        v
Private Endpoint & DNS Integration
        |
        v
Infrastructure Validation
```

## 8. Engineering Considerations

The architecture addresses:

- Network segmentation and controlled traffic flow.
- Reusable Terraform resource definitions.
- Hybrid connectivity dependencies.
- Private service access.
- Workload availability and traffic distribution.
- Subscription-specific infrastructure state.

The architecture represents the intended engineering design. Runtime availability, end-to-end connectivity and production readiness must be established through deployment and validation evidence.
