---
description: "MB startup, lifecycle, configuration, registry and reflection conventions"
---

# MB Startup and Discovery

Read this for startup, bootstrap, module discovery, configuration binding, settings, service registration, registries, cache policy, schema/model discovery, mapping registration, middleware, runtime seeding or lifecycle initialisation.

Start with the portable [holistic development architecture](../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md) and [Startup and discovery](../../DELIVERY.GUIDANCE/agents/conventions/foundations/startup.md). The human rationale and operational diagnostics reference is [Startup operational diagnostics](../../DOCUMENTATION/04.Architecture/ARCHITECTURE-STARTUP-OPERATIONAL-DIAGNOSTICS.md).

For the accessible concept-first explanation, read [Human Guidance](../../DELIVERY.GUIDANCE/IT/readme.md).

## MB lifecycle model

The MB host assembles typed participants through explicit phases:

1. preflight and host configuration;
2. module and assembly discovery;
3. contract participant collection;
4. pre-build service and configuration registration;
5. provider build and validation;
6. schema and persistence readiness;
7. post-build module initialisation;
8. ordered service configuration;
9. runtime seeding and external preparation;
10. middleware composition and readiness.

A participant must declare or clearly express its capability, lifecycle phase, lifetime, dependencies, ordering, idempotency and failure policy.

MB treats startup as platform assembly. Configuration, settings, storage schema, caching, mapping, registries and pipeline contributions are related startup concerns, but they are not one undifferentiated configuration mechanism. Each participant must retain a clear stewarding boundary and contract.

Use a registry when startup must hydrate and expose reusable stateful definitions,
providers or participants as a singleton. Use a repository when the capability is a
governed query or command over durable records. A registry may read from a database
or configuration during startup, but it must not become an accidental second
repository or source of truth.

Hard-wired registration remains possible for a small or early-stage host. Contract-based reflection is the preferred mature MB mechanism when discovery scope, activation, ordering, duplicate handling and startup diagnostics are implemented and tested. Do not reject reflection as "magic" while leaving the composition graph less visible through scattered hard-wired calls. The startup record must make discovered and registered participants understandable to maintainers and operators.

## MB startup contract vocabulary

| Responsibility | MB contract or mechanism |
| --- | --- |
| Typed configuration | `IConfigurationObject` |
| Stateful registry | `IHasRegistryService` |
| Module lifecycle | `IModuleAssemblyInitialiser` |
| Service configuration | `IServiceConfigurer` |
| Schema/model contribution | the established schema-definition contract and persistence model-builder seam |
| Cache provider or cacheable-object contribution | the established cache provider/object contract and cache registry |
| Runtime external seeding | `IModuleSeedingInitialiser` |
| Object mapping contribution | `IObjectMap<TFrom, TTo>` |
| Middleware contribution | `IHasMiddleware` |
| Explicit discovery exclusion | the established discovery-exclusion attribute/mechanism |
| Startup diagnostics | `IStartupDiagnosticsRegistryService` and structured phase records |

These names are the current MB contract vocabulary. BASE-only implementations, assembly scanning rules and compatibility seams remain in `base-architecture-bindings.instructions.md`.

## Discovery rules

Reflection must be scoped to eligible MB module assemblies, discovered through capability contracts, ordered deterministically and reported in startup diagnostics. Handle duplicate registrations, missing required participants, activation failures and explicit exclusions deliberately.

Keep configuration objects distinct from user-manageable settings: configuration supplies typed values needed to construct or operate services, while settings supply declared, validated and potentially scope-overridable choices. Schema and seed discovery must preserve design-time/runtime determinism. Runtime seeders must be idempotent. Cache and registry objects own timeout, cancellation, retry, fallback, duplicate and observability policy rather than exposing loose delegates through startup. Mapping contributions must preserve intentional DTO boundaries and provider-translatable projections.

BASE's discovery families are deliberately separate: individual `IDiscoverableDefinition`
objects feed specialized registries; `IConfigurationsGroup` objects are attributed,
host-bound hydrated singletons; `ISettingsGroup` and `IHasModuleSettingsDeclaration`
feed the settings-definition provider and catalogue seeding; and `IPermissionsGroup`
projects attributed constant fields into permission items, a permission registry and
permission catalogue seeding. Class-level and property/field-level attributes carry
the metadata, so a generic parent does not need compile-time references to provider
types in other assemblies.

Do not make readiness true until required startup phases have completed. A contract being discoverable is not enough; tests must verify that its lifecycle operation is invoked in the intended phase and order.

## Human implementation routing

- [Configuration and settings](../../DOCUMENTATION/04.Architecture/ARCHITECTURE-CONFIGURATION-AND-SETTINGS.md)
- [Policy configuration objects](../../DOCUMENTATION/04.Architecture/ARCHITECTURE-POLICY-CONFIGURATION-OBJECTS.md)
- [EF schema definitions](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-EF-SCHEMA-DEFINITIONS.md)
- [EF schema building](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-EF-SCHEMA-BUILDING.md)
- [Startup diagnostics implementation](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-PLAN-STARTUP-OPERATIONAL-DIAGNOSTICS.md)
