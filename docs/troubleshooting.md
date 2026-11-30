# Troubleshooting – netBridge

## 1. Overview

During netBridge development, several infrastructure and Terraform configuration challenges were investigated. This document records the key troubleshooting areas, their underlying causes and the corrective approach.

## 2. Azure Subscription and Service Principal Mismatch

**Issue:**

Terraform authentication failed because the configured application/client identity was not available in the selected Azure tenant.

**Root Cause:**

The service principal, application registration and Terraform provider authentication were not aligned with the intended tenant and subscription.

**Resolution Approach:**

- Verified the active Azure tenant using Azure CLI.
- Checked the configured client and tenant identifiers.
- Reviewed `ARM_*` environment variables.
- Confirmed service principal availability and role assignments.
- Revalidated the provider authentication configuration.

**Engineering Learning:** Azure CLI authentication and Terraform provider authentication must be checked independently.

## 3. Stale Terraform Backend Metadata

**Issue:**

Terraform continued referencing the previous AzureRM backend after the remote state storage account was removed and the backend configuration was changed.

**Root Cause:**

Terraform retained backend initialization metadata under the local `.terraform` directory.

**Resolution Approach:**

- Reviewed the existing backend configuration.
- Identified stale local initialization metadata.
- Preserved existing workspace state files.
- Reinitialized Terraform using the intended backend configuration.
- Verified workspace selection and state consistency.

**Engineering Learning:** Backend metadata and actual Terraform state files serve different purposes. Removing cached metadata must never be confused with deleting infrastructure state.

## 4. Incorrect Subnet CIDR Calculation

**Issue:**

The intended private endpoint subnet was:

```text
172.27.10.0/27
```

However, the following expression:

```hcl
cidrsubnet(var.vnet1-cidr, 11, 40)
```

returned:

```text
172.27.5.0/27
```

**Root Cause:**

The third argument of `cidrsubnet()` represents the subnet index, not an IP octet.

**Resolution Approach:**

Recalculated the subnet index and validated the generated prefix against the intended network range.

**Engineering Learning:** Always validate calculated CIDRs independently before applying infrastructure changes.

## 5. VNet Peering and Gateway Transit

**Issue:**

Hybrid connectivity requires more than creating VNet peering resources.

**Root Cause:**

Gateway transit and remote gateway settings must be configured on the correct peering directions. Routing and on-premises return paths must also be present.

**Resolution Approach:**

- Reviewed both directional peering configurations.
- Distinguished gateway transit from remote gateway usage.
- Reviewed UDR next-hop configuration.
- Identified the need for effective-route and end-to-end connectivity validation.

**Engineering Learning:** VNet peering does not automatically provide transitive connectivity to on-premises networks.

## 6. Terraform `count` and Resource References

**Issue:**

Resource references became difficult to manage when shared infrastructure components were declared using `count`.

**Root Cause:**

Terraform resources using `count` are represented as indexed collections. A single shared load balancer should not be modelled as multiple instances unnecessarily.

**Resolution Approach:**

- Reviewed the intended resource architecture.
- Distinguished shared resources from environment-specific resources.
- Retained `count` for genuinely repeated resources.
- Reviewed backend pool, probe, rule and NIC associations.

**Engineering Learning:** Choose resource iteration patterns based on infrastructure relationships, not simply to make every resource dynamic.

## 7. VM and OS Disk Replacement Risk

**Issue:**

Changing the OS disk SKU from `Standard_LRS` to `StandardSSD_LRS` raised concerns about Terraform proposing VM or disk replacement.

**Resolution Approach:**

- Inspected the Terraform plan.
- Reviewed provider resource behavior.
- Identified potential replacement operations.
- Considered backup and recovery requirements before making changes.

**Engineering Learning:** Never assume a storage configuration change is non-disruptive. Review replacement behavior before applying.

## 8. Troubleshooting Methodology

The project follows a structured diagnostic approach:

1. Identify the exact error or unexpected behavior.
2. Determine whether the issue is related to authentication, Terraform configuration, Azure resources or networking.
3. Inspect current state and configuration.
4. Identify the root cause.
5. Implement the smallest appropriate correction.
6. Run Terraform validation and review the plan.
7. Verify the affected functionality.
8. Document the outcome and remaining limitations.

## 9. Key Takeaway

The troubleshooting work strengthened practical understanding of Terraform state management, Azure identity, CIDR calculations, resource dependencies, hybrid routing and infrastructure change management.

Only fixes with supporting validation evidence should be marked as successfully resolved.