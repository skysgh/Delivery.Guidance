---
name: mb-capability-persistence
description: "Design the portable persistence side of an MB capability: database-first repositories, derived registries, entities, relationships, governed queryability, schema boundaries, migrations, and durable failure behaviour."
argument-hint: "Describe the entity, durable state, registry projection or external effect"
user-invocable: true
---

# MB capability persistence

Use after the foundation gate. Repository bindings provide the ORM and schema
extension names; this skill defines the portable ownership and source-of-truth
rules.

For a queryable capability, apply
[`mb-queryability`](../mb-queryability/SKILL.md) before exposing the repository
surface. This skill owns persistence policy; the queryability skill makes the
consumer-facing query language and its limits explicit.

## Database and registry

For durable, user-managed, audited, shared or recoverable state:

```text
command -> application policy -> repository -> owning database
                                      -> optional registry projection
```

Save to the database first. A registry may hydrate from it for faster lookup
only when stale-read tolerance and refresh/invalidation are explicit. It is a
derived accelerator, never an authority. A registry-authoritative object is
appropriate for genuinely non-durable process state, provider instances or
code/configuration-defined metadata where persistence would be artificial.

Most services also need a read acceleration layer. Use a startup-hydrated
registry for stable data that rarely changes, or a shorter-lived local or remote
cache when data can change but should not require a database round-trip on every
read. Keep the database authoritative for durable state and state freshness,
invalidation, refresh, stale-read and failure behaviour explicitly. When an
external provider is involved, its provider-result cache is an additional outer
layer for cost, quota, latency and dependency protection, not a replacement for
the local repository/registry decision. Universal cache infrastructure remains a
future platform convergence.

Use existing short, medium and longer cache-duration vocabulary. Define
post-commit invalidation or refresh, key-based scope separation, and
single-flight behaviour for cache misses. Add focused tests for population,
expiry, concurrent misses, failed refresh and authorization separation.
Allow an explicit no-cache decision where correctness, privacy, retention or
cost makes caching inappropriate. Do not create a new universal cache service
inside an individual capability.

Older systems may contain registries without matching tables. Treat that as
known migration debt: do not silently retrofit unrelated areas, but record a
bounded path toward database authority when touching one.

## Entity and repository boundary

Start from identity, lifecycle, relationships, ownership, classification and
rules, not from a blank list of columns. Reuse established contracts and entity
bases. Keep infrastructure-managed audit/storage metadata out of caller input.
Put repository ports inward and implementations in the persistence boundary.
Repositories own visibility, concurrency, transaction and persistence policy.

Relationships are domain decisions, not merely foreign-key columns. Define
cardinality, ownership, duplicate handling, effective dates, deletion behaviour
and authorization. Prevent shadow properties, duplicate relationships and
unbounded navigation graphs.

## Queryable reads

Expose a governed `IQueryable` source, never an unrestricted entity set.
Apply visibility, classification and sharing policy before consumer shaping;
project to an intentional application DTO; then apply allowed filtering,
ordering, selection, expansion and bounded paging. Define stable ordering,
maximum cost, timeout, cancellation and rejected-query behaviour.

Writes are different: use explicit commands, validation, authorization,
idempotency, transaction and transition rules. Do not accept arbitrary graphs
because reads are queryable.

## Gate

Verify source-of-truth ownership, repository policy, relationship semantics,
query limits, migration/model agreement and recovery behaviour before declaring
persistence complete.
