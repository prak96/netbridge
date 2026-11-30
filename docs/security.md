# Security Design – netBridge

## 1. Security Overview

Security is considered across the netBridge infrastructure lifecycle, covering identity management, network segmentation, private connectivity, credential handling and Terraform state protection.

## 2. Identity and Access Management

Azure authentication is handled through an approved deployment identity.

Security considerations:

- Use dedicated service principals or federated identities for automation.
- Apply least-privilege Azure RBAC permissions.
- Validate tenant and subscription context before deployment.
- Avoid unnecessary Owner-level permissions.
- Rotate credentials if exposed.
- Prefer managed identity or workload identity where supported.

## 3. Credential and Secret Management

Sensitive values must not be hardcoded into Terraform configuration.

Examples include:

- Windows administrator passwords.
- Service principal secrets.
- Storage account keys.
- SAS tokens.
- Certificates and private keys.

Recommended practices:

- Use sensitive Terraform variables.
- Store secrets in an approved secret-management service.
- Exclude sensitive `.tfvars` files from Git.
- Restrict access to Terraform state and plan files.

**Important:** Terraform's `sensitive = true` masks values in normal CLI output but does not prevent them from being stored in state.

## 4. Network Security

Network segmentation is implemented through separate subnets and NSGs.

Security principles:

- Restrict inbound access to approved sources.
- Permit only required application ports.
- Avoid unrestricted management access.
- Review outbound communication requirements.
- Validate effective NSG rules.
- Apply route tables only to intended subnets.

## 5. Private Storage Connectivity

The Blob Storage design uses Azure Private Endpoint and Private DNS integration.

Security considerations:

- Restrict storage access according to the intended network policy.
- Review public network access settings.
- Verify private endpoint approval.
- Validate private DNS resolution.
- Apply appropriate Blob data-plane RBAC permissions.
- Avoid distributing storage account keys.

A private endpoint does not automatically disable the public storage endpoint.

## 6. Terraform State Protection

Terraform state can contain sensitive infrastructure attributes and credentials.

Recommended controls:

- Never commit state files.
- Restrict local state-file access.
- Use encrypted remote state for shared environments.
- Enable locking and recovery/versioning where supported.
- Protect saved plan files.
- Keep provider lock files under version control.

## 7. Security Validation Checklist

- [ ] No credentials committed to Git.
- [ ] Sensitive variable files excluded from source control.
- [ ] Correct Azure tenant and subscription selected.
- [ ] Deployment identity follows least privilege.
- [ ] NSGs restrict unnecessary inbound access.
- [ ] No unintended public IP exposure.
- [ ] Storage public access configured intentionally.
- [ ] Private endpoint and DNS configuration reviewed.
- [ ] Terraform state and plan artifacts protected.

## 8. Security Improvement Areas

Further improvements for a production-oriented implementation include:

- Azure Key Vault integration.
- GitHub Actions with OIDC authentication.
- Centralized monitoring and security logging.
- Azure Policy enforcement.
- Automated infrastructure security checks.
- Periodic RBAC and NSG reviews.

## 9. Conclusion

The security approach emphasizes controlled access, network isolation, secret protection and secure infrastructure management.

Security should be continuously reviewed through configuration inspection and runtime validation rather than assumed from resource deployment alone.