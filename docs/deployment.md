# Deployment Guide – netBridge

## 1. Prerequisites

Before deploying netBridge, ensure the following tools and access are available:

| Requirement | Purpose |
|---|---|
| Terraform 1.9.x | Infrastructure provisioning |
| AzureRM Provider 5.x | Azure resource management |
| Azure CLI | Azure authentication and subscription management |
| Azure Subscription | Target infrastructure environment |
| Service Principal / Approved Identity | Terraform authentication |
| Git | Source-code management |

## 2. Clone the Repository

```bash
git clone https://github.com/prak96/netbridge.git
cd netbridge
```

Navigate to the Terraform configuration directory.

## 3. Azure Authentication

Authenticate to the intended Azure tenant:

```bash
az login
```

Verify the active subscription:

```bash
az account show
```

Before deployment, confirm:

- Correct tenant.
- Correct subscription.
- Valid deployment identity.
- Required Azure RBAC permissions.
- No conflicting authentication environment variables.

## 4. Terraform Initialization

Initialize the Terraform working directory:

```bash
terraform init
```

Verify the selected workspace:

```bash
terraform workspace list
terraform workspace show
```

The project explored separate workspaces:

```text
free-infra
paid-infra
```

These provide separate Terraform state instances, subject to the selected backend.

## 5. Configuration Validation

Format the Terraform configuration:

```bash
terraform fmt -recursive
```

Validate the configuration:

```bash
terraform validate
```

Review variable values, resource dependencies, provider configuration and subnet calculations before proceeding.

## 6. Infrastructure Planning

Generate the execution plan:

```bash
terraform plan -var-file="environment.tfvars"
```

Review the proposed changes carefully.

Pay particular attention to:

- Resource creation and deletion.
- VM and OS disk replacement.
- VNet and subnet address allocation.
- NSG associations.
- Load-balancer backend relationships.
- VNet peering configuration.
- Route-table associations.
- Private endpoint and DNS dependencies.

Unexpected resource replacement should be investigated before applying.

## 7. Infrastructure Deployment

After reviewing the plan:

```bash
terraform apply -var-file="environment.tfvars"
```

Apply only against the intended subscription and workspace.

## 8. Post-Deployment Verification

After deployment, inspect the following:

| Component | Verification |
|---|---|
| Virtual Networks | Correct address spaces |
| Subnets | Correct CIDR allocation |
| NSGs | Expected rules and associations |
| Windows VMs | Provisioning and power state |
| Internal Load Balancer | Frontend and backend health |
| VNet Peering | Connected state |
| Route Tables | Correct next-hop configuration |
| Private Endpoint | Approved connection state |
| Private DNS | Private IP resolution |

## 9. Cleanup

Delete Resources using command:

```bash
terraform destroy
```

Before removing resources:

```bash
terraform workspace show
terraform plan -destroy -var-file="environment.tfvars"
```

Review the destruction plan, preserve required data and obtain approval before proceeding.

Avoid destroying shared VPN resources or infrastructure outside the intended Terraform scope.

## 10. Deployment Considerations

- Protect Terraform state and plan files.
- Never commit passwords, secrets or sensitive `.tfvars` files.
- Verify the subscription before every deployment.
- Maintain backups before state migrations.
- Review resource replacement before applying changes.

**Note:** This guide describes the deployment workflow. Successful deployment of individual resources and end-to-end connectivity should be supported by actual execution evidence.
