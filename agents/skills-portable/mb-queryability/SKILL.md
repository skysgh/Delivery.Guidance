---
name: mb-queryability
description: "Design governed IQueryable read capabilities for MachineBrains services: safe DTO projections, visibility, filtering, ordering, paging, expansion, cost limits, cancellation and query tests."
argument-hint: "Describe the information consumers need to query and the allowed read shapes"
user-invocable: true
---

# Teach and design governed queryability

Use this skill when a service, repository, application service or endpoint
needs flexible reads. It is portable MB guidance; repository bindings provide
the concrete ORM, repository base, controller, OData or transport mechanisms.

The purpose is not to expose a database. The purpose is to offer one deliberate
read capability that approved consumers can safely shape without requiring a
new endpoint for every list, report or screen.

## The mental model

Start with the complete ownership path:

```text
authorised source
  -> repository-owned visibility and persistence policy
  -> application-owned DTO projection
  -> permitted query composition
  -> bounded transport response
```

`IQueryable<T>` is useful because the query can remain composable until the
boundary that understands the consumer's requested shape. It is not a security
boundary by itself. A public entity set, unrestricted navigation graph or
unbounded expression is a defect even when it is technically queryable.

## Queryability gate

Record before implementation:

1. the consumer capability and expected read shapes;
2. the source of truth and repository visibility policy;
3. the application-owned DTO or projection boundary;
4. fields that may be selected, filtered or ordered;
5. relationships that may be expanded and the maximum depth;
6. stable default ordering and pagination rules;
7. maximum page size, query cost, duration and cancellation behaviour;
8. classification, redaction and audit requirements; and
9. the error contract for unsupported, unauthorized or expensive queries.

Apply row and field visibility before consumer shaping. A select operation must
not reveal a field the caller could not otherwise see. A filter must not bypass
row policy. An expand must not create an unbounded graph or cross an ownership
boundary.

## Layer ownership

- **Repository** owns the governed source, visibility, classification,
  sharing, persistence restrictions and composable query surface.
- **Application service** owns use-case authorization context, DTO projection,
  consumer policy and application-level query restrictions.
- **Transport boundary** owns protocol metadata, allowed query syntax, limits,
  status/error semantics and cancellation propagation.
- **Persistence provider** translates the approved expression; it must not be
  exposed as an unrestricted escape hatch.

Never bypass the repository with direct persistence-context access. Never
materialize the full entity set merely to avoid designing a composable query.
Keep projections provider-translatable until the intended materialization point.

## Reads are not writes

Flexible reads do not justify arbitrary writes. Commands need explicit input
contracts, validation, authorization, idempotency, transaction boundaries and
state-transition rules. Do not accept arbitrary object graphs or expression
trees because the corresponding read is queryable.

For genuinely remote-only providers, do not pretend a network operation is
`IQueryable`. Keep the operation bounded and typed, document the provider,
cost and rate-limit reason, and expose a governed queryable surface only for
results that are actually stored or catalogued.

## Evidence and tests

Before handing the capability to the vertical-slice workflow, verify:

- the DTO/projection is intentional and contains no persistence metadata or
  unrestricted navigation;
- visibility and authorization are applied before shaping;
- allowed filters, ordering, selection, expansion and paging are explicit;
- default ordering, maximum work, timeout and cancellation are defined;
- unsupported and unauthorized queries fail visibly;
- mapping remains provider-translatable; and
- tests cover allowed queries, denied data, rejected shapes, limits,
  cancellation and persistence/query failures.

Read the portable [IQueryable and Governed Queryability](../../../DELIVERY.GUIDANCE/agents/conventions/foundations/iqueryable.md)
guidance for the governing rationale. This skill does not replace contract,
persistence, application, interface, security or completion guidance.
