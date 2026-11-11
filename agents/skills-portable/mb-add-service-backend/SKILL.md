---
name: mb-add-service-backend
description: "Design a portable backend service capability using a database-first repository, a startup-hydrated registry, or both, with explicit contracts, queryability, authorization, mapping, tests and failure behaviour."
argument-hint: "Describe the capability, owner, durable state and read/write behaviour"
user-invocable: true
---

# Add a portable backend service

Use this route for the application-facing service side of an internal
capability or an external-provider capability. It coordinates the portable
capability skills without naming an ORM, framework or repository-specific base
class.

## Choose the source of truth

| Capability | Shape |
| --- | --- |
| Durable, shared, audited or user-managed state | Database-first repository |
| Process participants, provider instances or code/configuration metadata | Startup-hydrated registry |
| Durable state with fast lookup | Repository plus derived registry/cache |

A registry is not a second database. Durable writes go to the repository first.
Derived state needs explicit freshness, invalidation, stale-read and failure
rules. A registry may be authoritative only for genuinely non-durable process
state or metadata whose persistence would be artificial.

## Cache symmetry

Almost every service should avoid sending every read to the database or
rebuilding stable startup state repeatedly. Choose the appropriate local
acceleration:

- a registry hydrated or prefed at startup for stable definitions and data that
  rarely changes; or
- a shorter-lived local or remote cache for data that may change but does not
  need a database round-trip on every read.

The database remains the source of truth for durable data. State the cache
duration, invalidation, refresh, stale-read tolerance, concurrency/single-flight
and failure policy explicitly.

When a service also calls an external provider, add a second, outer cache layer
around that provider call. The normal service cache reduces database work for
frontend and application reads; the external-result cache additionally reduces
cost, quota use, latency and dependency pressure. Keep the two layers'
freshness, keys, legal retention, invalidation and observability distinct. An
external cache is not a replacement for deciding whether local data needs a
repository or registry.

Universal cache infrastructure is a future platform convergence. Do not invent
a new cross-service cache abstraction in an individual capability; use the
existing platform mechanisms and record the eventual consolidation work.

Use the existing short, medium and longer cache-duration vocabulary rather than
inventing a new duration category for each service. The future universal cache
service should accept where and for how long a result may persist while
retaining source-of-truth and authorization rules.

Cache keys must include every dimension that affects visibility, authorization,
classification, tenant/workspace, locale, provider, query variant or result
shape. Prefer key-based separation within shared cache infrastructure rather
than creating a separate physical cache per capability. Never allow one scope
to satisfy another scope.

Writes must define post-commit invalidation, update, refresh or invalidation
publication. Failed writes must not update the cache as if they succeeded.
Misses and refreshes must define single-flight/stampede protection,
stale-if-error, negative caching and failure cooldown where applicable.

Caching is not mandatory where it weakens correctness, violates retention
terms, copies sensitive data unnecessarily or provides no meaningful benefit.
Record the no-cache reason, freshness expectation and cost impact.

Add behavioural tests for population, expiry, concurrent misses, failed refresh,
stale-if-error where allowed, authorization-key separation, write invalidation
and the declared no-cache path. Metrics, distributed-cache choice and
encryption implementation are future platform work, not new per-service
abstractions.

## Required decisions

Record the owner, domain, vocabulary, actor, classification, source of truth,
repository/registry boundary, query language, commands, lifecycle, authorization,
audit, mapping, retention, failure/recovery and out-of-scope work before files
are created.

Use:

- [`mb-capability-foundation`](../mb-capability-foundation/SKILL.md) for
  ownership and contracts;
- [`mb-capability-persistence`](../mb-capability-persistence/SKILL.md) for
  entities, repositories, registries and schema policy;
- [`mb-capability-application`](../mb-capability-application/SKILL.md) for
  DTOs, maps, policy and use cases;
- [`mb-capability-interface`](../mb-capability-interface/SKILL.md) for the
  public transport boundary; and
- [`mb-capability-completion`](../mb-capability-completion/SKILL.md) for tests,
  discovery and operational evidence.

## Naming and schema invariant

Do not repeat governed vocabulary as magic strings. Define routes, permissions,
configuration keys, provider identifiers, persistence schema/table/field names
and other stable keys once at the narrowest boundary that owns their meaning
and reuse them across siblings and related consumers. Follow the template LDM's
constants pattern: keep values close enough to their owner to remain
understandable, but lift genuinely shared vocabulary rather than redefining it
in each sibling. A literal is allowed in the defining declaration or an
explicitly external protocol, not in repeated consumers.

Schema and persistence names must derive from the owning module/LDM substrate
or equivalent authoritative module identity. Every persisted entity needs one
discoverable schema mapping, and tests must catch missing mappings, provider
default schemas, shadow relationships and model/migration drift.

## Completion gate

The service is complete only when the source-of-truth decision, governed reads,
explicit writes, authorization, mappings, failure behaviour, focused tests and
operational validation are evidenced. If a client consumer is useful, invoke
the portable frontend/data-agent route for a reference demonstration; do not
invent unsupported write operations.
