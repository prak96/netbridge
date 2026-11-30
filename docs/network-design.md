# Network Design – netBridge

## 1. Network Overview

The netBridge project uses two Azure Virtual Networks to separate workload infrastructure from an existing VPN-connected network.

| Network | CIDR | Purpose |
|---|---|---|
| Workload VNet | `172.27.0.0/16` | Azure workload resources |
| VPN VNet | `192.168.0.0/16` | Existing VPN connectivity |

<img width="2332" height="2072" alt="image" src="https://github.com/user-attachments/assets/e922b00d-97cf-41b0-bc1a-3397501c6d57" />



The address spaces are selected to support subnet segmentation and avoid overlap between the two VNets. On-premises address ranges must also be checked before establishing connectivity.

## 2. Subnet Segmentation

The workload VNet is divided into environment-specific subnets.

Terraform uses `count` and `cidrsubnet()` to generate subnet configurations dynamically.

Example:

```hcl
address_prefixes = [
  cidrsubnet(var.vnet1-cidr, 8, count.index)
]
```

This approach allows subnet creation based on the configured environment list.

**Design consideration:** Since `count` uses numeric indexes, changing the order of environment names can affect Terraform resource addressing. Environment ordering should therefore be maintained carefully.

## 3. Network Security Groups

Environment-specific NSGs are used to control network communication.

Security rules should follow these principles:

- Allow only required source and destination ranges.
- Restrict management access to approved networks.
- Avoid unrestricted inbound Internet access.
- Define explicit application communication requirements.
- Review rule priorities and conflicting rules.
- Associate each NSG with its intended subnet.

NSG presence alone does not guarantee security; effective rules must be validated.

## 4. VNet Peering

The workload VNet is designed to peer with the existing VPN VNet.

The intended connectivity requires complementary peering configurations:

| Peering Configuration | Purpose |
|---|---|
| Allow Gateway Transit | Allows the VPN VNet to share its gateway |
| Use Remote Gateways | Allows the workload VNet to use the remote gateway |
| Allow Virtual Network Access | Enables communication across peered VNets |

Gateway transit must be configured on the gateway-owning side, while remote gateway usage is configured on the consuming side.

Both peering directions must be configured correctly.

**Important:** VNet peering is not transitive by default. Peering alone does not guarantee access to on-premises networks.

## 5. On-Premises Routing

The project includes a route-table design for directing on-premises address prefixes through the virtual network gateway.

Example:

```hcl
name = "onprem-${replace(
  var.onprem_address_prefixes[count.index],
  "/",
  "-"
)}"

next_hop_type = "VirtualNetworkGateway"
```

The `replace()` function converts CIDR notation into a route-friendly resource name.

For example:

```text
10.20.0.0/16
       |
       v
10.20.0.0-16
       |
       v
onprem-10.20.0.0-16
```

Route tables must be associated with the appropriate workload subnets.

End-to-end connectivity also requires correct VPN gateway configuration, on-premises return routes and firewall permissions.

## 6. Private Endpoint Networking

A dedicated subnet is planned for Azure Storage Private Endpoint connectivity.

Target subnet:

```text
172.27.10.0/27
```

The endpoint is intended to connect to the Blob service using a private IP address.

Private DNS integration uses:

```text
privatelink.blob.core.windows.net
```

The private DNS zone must be linked to the workload VNet, and clients must use a DNS resolution path that can query the zone.

## 7. Azure Bastion Addressing

The VPN VNet design also explored the following Bastion subnet:

```text
192.168.2.0/27
```

The subnet calculation was corrected during development:

```hcl
cidrsubnet(var.vnet2-cidr, 11, 8)
```

This produces the intended `192.168.2.0/27` range when the parent VNet is `192.168.0.0/16`.

Bastion deployment itself must be verified separately.

## 8. Network Validation

The following checks are important:

- Verify VNet and subnet address spaces.
- Confirm there are no overlapping CIDRs.
- Verify NSG-to-subnet associations.
- Confirm both VNet peerings reach `Connected`.
- Inspect gateway transit configuration.
- Validate effective routes on workload NICs.
- Test approved on-premises destinations.
- Confirm private DNS resolves to the endpoint IP.
- Validate TCP connectivity to required service ports.

## 9. Design Outcome

The network design demonstrates practical understanding of Azure subnetting, network segmentation, NSG controls, VNet peering, gateway routing and private service connectivity.

Deployment and end-to-end connectivity results should be documented separately using actual Azure validation evidence.
