---
name: mb-startup-and-discovery
description: "Design or review MachineBrains startup composition and reflection discovery: configuration, registries, lifecycle, schema and mapping participants, middleware, seeders, readiness and diagnostics."
argument-hint: "Describe the startup participant, discovery contract or readiness change"
user-invocable: true
---

# MB startup and discovery

Use this skill when adding or changing startup participants, configuration,
registries, schema/model discovery, object maps, middleware, seeders, lifecycle
initializers or readiness.

## Startup phases

Treat startup as typed platform assembly:

```text
preflight
  -> module/assembly discovery
    -> participant collection
      -> pre-build registration and validation
        -> schema/provider readiness
          -> module initialization
            -> ordered service configuration
              -> runtime seeding/external preparation
                -> middleware and readiness
```

Every participant must have an explicit capability, lifecycle phase, lifetime,
dependencies, ordering, idempotency and failure policy.

## Reflection is scoped composition

Use reflection only to discover contract-bearing participants in eligible
assemblies. Define deterministic ordering, duplicate handling, activation
failures, explicit exclusions and startup diagnostics. Do not use reflection
to conceal unclear ownership or missing contracts.

Keep configuration distinct from user-manageable settings. Keep registries
distinct from repositories: a registry owns lookup, hydration, lifetime and
duplicate policy; a repository owns governed durable records.

## Readiness and evidence

Required discovery or invocation failures must prevent readiness and identify
the module, contract category and participant. Optional degradation must be
explicit and record its impact. A discovered type that is never invoked is not
implemented.

Test discovery scope, ordering, invocation phase, duplicate handling,
activation failure and readiness. Record operational diagnostics sufficient for
an operator to understand what was discovered and registered.

## Gate

Before completion, verify every applicable schema, map, service, registry,
configuration/settings group, permission, middleware, initializer and seeder
participant, including its lifetime, startup phase and failure behaviour.
