---
description: "MB security, identity, authorisation, classification, audit and data-protection conventions"
---

# MB Security and Data

Read this for authentication, identity, cookies, authorisation, permissions, classification, personal data, auditability, privacy, recovery or data access.

Start with the portable data-protection and security conventions. For MB rationale, use:

- [Federated identity](../../DOCUMENTATION/04.Architecture/ARCHITECTURE-FEDERATED-IDENTITY.md)
- [Security policy registration](../../DOCUMENTATION/04.Architecture/ARCHITECTURE-SECURITY-POLICY-REGISTRATION.md)
- [Share-based access](../../DOCUMENTATION/04.Architecture/ARCHITECTURE-SHARE-BASED-ACCESS.md)
- [Permission model](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-PERMISSION-MODEL.md)
- [IDAM claims and access mapping](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-IDAM-CLAIMS-AND-ACCESS-MAPPING.md)

## Identity and tokens

Use stable identity-provider identifiers, including OIDC `sid` and `sub`, rather than email addresses as the primary identity. Keep tokens in HttpOnly cookies. Do not use localStorage or sessionStorage for credentials or tokens. Do not add a development-only bearer-token fallback.

Authentication establishes identity. Authorisation decides whether the identified actor may perform the operation against the particular resource, relationship, classification and state.

## Authorisation and data

Treat authorisation as a property of the data access path, not merely a controller attribute. The repository and application-service boundaries must preserve visibility, share, classification, workspace, permission and state-transition policy.

Do not expose domain, persistence or raw authorisation records directly. Use application-owned DTOs, explicit mappings, purpose-specific disclosure and audited operations.

## Auditability and recovery

Record who performed a significant operation, what resource and scope were involved, why it was allowed, what changed and whether the operation succeeded. Keep storage and audit metadata infrastructure-managed rather than caller-controlled.

Do not physically delete ordinary business history where continuity and auditability are required. Privacy erasure must use the approved depersonalisation or reassociation process and must preserve the integrity of the remaining audit trail.

Failures must be visible, diagnosable and recoverable. Do not turn security or data-policy failures into silent empty results or unlogged fallbacks.
