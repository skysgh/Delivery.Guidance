---
name: mb-capability-application
description: "Build the portable application seam for an MB capability: explicit DTOs, maps, provider-translatable IQueryable projections, authorization, validation, lifecycle transitions, and use-case orchestration."
argument-hint: "Describe the read shapes, commands, transitions and authorization rules"
user-invocable: true
---

# MB capability application seam

Use after ownership and persistence decisions are settled. The application
layer owns use-case composition and consumer contracts, not database or
transport implementation details.

For flexible reads, use
[`mb-queryability`](../mb-queryability/SKILL.md) with this skill. Queryability
defines the permitted read language; this skill owns the DTO projection,
authorization context and application composition.

## Contracts and mapping

Create application-owned DTOs for intentional consumer shapes. Separate read,
create and update contracts when their allowed fields or lifecycle differ.
Never expose domain entities, persistence records, raw authorization data,
storage metadata or unrestricted navigations.

Map every source and destination property explicitly. Read projections must
remain provider-translatable and composable. Mapping is an evolution and
security boundary, not a cosmetic conversion.

## Service responsibilities

The application service:

- composes governed repository or registry queries;
- applies authorization, visibility, classification and scope policy;
- projects to DTOs;
- validates explicit commands;
- injects infrastructure-owned metadata;
- owns use-case orchestration and transition rules;
- preserves cancellation and failure semantics; and
- returns a bounded query contract where queryability is intended.

Use the established application-service contract and lifecycle/base family
from the repository binding. Do not bypass repositories with a persistence
context or turn a registry into a second repository.

## Slice versus flow

A slice owns one coherent capability and its test boundary. A flow coordinates
already-owned slices, decisions or state transitions across boundaries. Keep
reusable rules and data ownership in slices; keep cross-capability sequencing,
permissions, transaction boundaries, retries, audit effects and recovery in
the flow.

## Gate

Verify DTO boundaries, explicit maps, provider translation, authorization before
shaping, command validation, transition semantics, cancellation and failure
paths. Test allowed and denied reads, rejected writes and expensive queries.
