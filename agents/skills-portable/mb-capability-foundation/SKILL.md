---
name: mb-capability-foundation
description: "Establish the portable MachineBrains foundation for a new capability: identify the LDM, domain, ownership, contracts, project boundaries, source of truth, slice versus flow, and maintainable folder and naming structure before implementation."
argument-hint: "Describe the capability and its owning boundary"
user-invocable: true
---

# MB capability foundation

Use this before creating a service, entity, endpoint, registry or vertical
slice. It is portable MB guidance; repository bindings supply concrete project
names, base classes and discovery contracts.

Before finalising the foundation, use
[`mb-contract-driven-composition`](../mb-contract-driven-composition/SKILL.md)
to identify the meaningful object and service contracts that downstream schema,
mapping, validation, policy and presentation infrastructure will consume.
When the capability has flexible reads, also use
[`mb-queryability`](../mb-queryability/SKILL.md) to define the safe query
language before choosing repository, application or transport shapes.
When the capability coordinates multiple independently meaningful capabilities,
use [`mb-horizontal-flows`](../mb-horizontal-flows/SKILL.md) to define the
journey, hand-offs and recovery boundary.

## Required decisions

Record:

- the outcome and conceptual meaning;
- owning LDM and domain;
- actor/consumer and data classification;
- `{ServiceName}` and stable vocabulary;
- durable state, external effects and source of truth;
- repository, registry or external-provider path;
- authorization, lifecycle, audit, failure and recovery obligations;
- what is out of scope; and
- whether this is one slice or a flow coordinating existing slices.

An LDM is a delivery, ownership and operational boundary, not automatically one
domain, aggregate or database. A domain is a coherent problem space. Do not let
a UI, endpoint, table, vendor or organisation chart choose ownership by accident.

## Boundaries and dependency direction

Projects and namespaces must express responsibility:

```text
interface -> application -> domain contracts
infrastructure implements domain/application ports
```

Domain meaning must not depend on transport, persistence providers, vendors or
framework details. Shared code is narrow vocabulary, not a dumping ground.
Application code coordinates use cases and maps consumer shapes; it does not
become a second domain or persistence layer.

Use an existing contract, property vocabulary, base type or registry before
inventing one. Add a structural contract only when a consumer needs it for
capability, mapping, schema, validation, discovery or policy. Preserve
substitutability and make ownership, preconditions, postconditions and failure
behaviour explicit.

## Repetition and maintainability

Search for at least two real examples before abstracting. Abstract stable
invariants, not incidental names. A third plausible use should become clearer,
not merely configurable. Keep domain-specific rules at the owning boundary.
Organise physical folders and namespaces consistently so maintainers and agents
can find the same responsibility in the same place.

Every new production type and meaningful member needs accurate documentation.
Use teaching comments for non-obvious boundaries: objective, neighbouring data
flow, ownership, invariant and rejected alternative. Reuse accurate inherited
documentation; never copy stale comments.

## Gate

Do not create implementation files until ownership, contract vocabulary,
project/namespace placement, source of truth, security obligations and
deliberate deferrals are recorded. A repository binding may qualify this shape,
but must record the divergence rather than silently replacing it.
