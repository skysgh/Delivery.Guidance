---
name: mb-security-and-data
description: "Design or review security and data boundaries for MachineBrains capabilities: identity, authorization, classification, privacy, sharing, auditability, cookies, tokens, recovery and governed data access."
argument-hint: "Describe the protected data, actors, permissions and security boundary"
user-invocable: true
---

# MB security and data

Use this skill whenever a capability handles identity, permissions, personal,
confidential or security-sensitive data. Security is a boundary requirement,
not a later hardening pass.

## Identity and credentials

Use stable identity-provider identifiers such as OIDC `sid` and `sub`, not an
email address, as the primary identity. Keep tokens in HttpOnly cookies. Do not
add localStorage/sessionStorage credentials or development-only bearer-token
fallbacks.

Authentication establishes who the actor is. Authorization decides whether
that actor may perform an operation against the particular resource,
relationship, classification and lifecycle state.

## Authorization belongs to the data path

Preserve authorization at repository and application boundaries, not only in a
controller attribute. Govern visibility, workspace/share scope, classification,
state and purpose before applying consumer shaping:

```text
identity
  -> authorization context
    -> repository visibility
      -> application policy and DTO projection
        -> transport response
```

Do not expose raw domain, persistence or authorization records. Use
application-owned DTOs, explicit mappings and purpose-specific disclosure.
Commands need validation, authorization, idempotency, transaction and audit
rules.

## Privacy, audit and recovery

Identify personal/confidential data, classification, retention, disclosure,
erasure and recovery obligations before implementation. Record significant
operations with actor, resource, scope, reason, change and outcome. Keep storage
and audit metadata infrastructure-managed.

Do not physically delete ordinary history where continuity is required. Use the
approved depersonalization/reassociation process for privacy erasure. Failures
must remain visible, diagnosable and recoverable; never convert a policy
failure into an unlogged empty result.

## Gate

Verify allowed and denied reads/writes, row-level visibility, classification,
redaction, credential handling, audit evidence, privacy behaviour and failure
recovery. Document deliberate disclosure or retention decisions.
