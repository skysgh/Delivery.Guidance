---
name: mb-architecture-conformance
description: 'Validate service code against the portable LDM, project, contract, vocabulary, schema, mapping, discovery and vertical-slice architecture.'
argument-hint: 'Name the LDM, project, slice or changed paths to validate'
user-invocable: true
---

# Validate Architecture Conformance

Use this skill when the question is whether existing work follows the architecture,
not merely whether it compiles.

## Read First

Read [Task routes](../../../DELIVERY.GUIDANCE/agents/conventions/development/task-routes.md),
[Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md),
the applicable project and startup bindings, and [Done](../../../DELIVERY.GUIDANCE/agents/conventions/development/done.md).

## Validate

For each changed capability, check:

1. LDM and domain ownership are named.
2. Project, namespace and `Domains/{Domain}` placement agree.
3. Contracts exist before implementations and existing property vocabulary is reused.
4. Services, registries and repositories have distinct responsibilities.
5. Queryable reads follow the governed application-service/repository path.
6. Schemas use contract and relationship extensions before primitives.
7. Maps preserve explicit source, destination, security and query translation rules.
8. Discovery has scope, ordering, duplicate handling and diagnostics.
9. Configuration, settings, permissions and other definition families remain separate.
10. Tests prove success, denial, failure, determinism and persistence behavior where relevant.

Report conformance, findings, evidence, unresolved decisions and residual risk.
Do not turn a green build into an architecture approval.