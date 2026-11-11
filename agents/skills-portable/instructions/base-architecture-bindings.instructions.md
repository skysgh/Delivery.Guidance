---
description: "BASE implementation bindings for portable slices, flows, queryable access and startup discovery"
---

# BASE Architecture Bindings

Before changing BASE code, read `../../DELIVERY.GUIDANCE/AGENTS.md` and the applicable portable conventions. This document supplies the BASE-specific names that the portable guidance intentionally omits.

For the accessible explanation of the shared design, read [Human Guidance](../../DELIVERY.GUIDANCE/IT/readme.md). Then use this binding for concrete BASE classes, assemblies and lifecycle seams.

## Binding rule

Use the portable concept first, then its BASE implementation. A BASE type name is not itself the pattern. It is the local mechanism that fulfils the pattern's purpose and invariants.

## Vertical access pattern

The BASE end-to-end access path is:

`Interface controller -> Application service -> Repository -> DbContext`

Use the existing BASE controller, application-service and repository base contracts documented in `.github/copilot-instructions.md` and in the canonical API access reference. Repositories MUST expose governed `IQueryable` surfaces for queryable reads; application services compose those queries and controllers invoke the application services. Enforce security, projection and query restrictions at the repository and application-service boundaries, and never bypass them with direct `DbContext` access. Follow the portable [holistic development architecture](../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md) for the contract, base-type, schema, mapping and slice order.

## Local bindings

When implementing a managed-item or lifecycle slice, prefer the existing `CrudStateControllerBase`, `SimpleCrudStateControllerBase`, `CrustStateAppServiceBase`, `SimpleCrustStateAppServiceBase`, `ICrustStateRepository` and `CrustStateRepositoryBase` families where their responsibilities match. Confirm the generic parameters and transition model in the current source before use.

When adding a domain-specific slice, keep its local DTOs in the Application layer, use the existing object-map contracts, and expose infrastructure through the Application boundary. Do not create a bespoke base class solely to avoid understanding an existing one.

Use the repository path for persisted, governed data:
`Controller -> Application Service -> Repository -> DbContext`. Use the registry path for stateful singleton definitions or providers hydrated during startup from configuration, database state or both. A registry is not a repository or a general-purpose collection; it owns lookup, duplicate, lifetime and hydration policy.

### Service registration and lifetime bindings

BASE discovers eligible service implementations through the startup reflection
pipeline (`DiscoverServices`). The implementation or its service contract inherits a
lifecycle marker, and the marker determines the DI lifetime:

The current BASE contract is `IHasLifecycle` with derived markers such as
`IHasSingletonLifecycle`, `IHasScopedLifecycle` and `IHasTransientLifecycle`. There
is no live `IHasServiceLifecycle` interface in the current source. Do not introduce
that name as a parallel hierarchy merely because it sounds like the pattern name.

| BASE purpose | Live BASE binding | Normal lifetime |
| --- | --- | --- |
| Stateless or startup-hydrated Infrastructure service | `InfrastructureSingletonServiceBase`, `IHasSingletonService` or `IHasSingletonLifecycle` | Singleton |
| Stateless Domain service | `DomainServiceBase`, `IHasDomainSingletonService` or the inherited singleton marker | Singleton |
| Request-oriented Application service | `ApplicationServiceBase`, `IHasApplicationScopeService` or `IHasScopedLifecycle` | Scoped |
| HTTP controller | `BASEControllerBase`, which implements `IHasScopedLifecycle` | Scoped |
| Repository/unit-of-work participant | `IHasRepository`, `IHasScopedLifecycle` and the applicable repository base | Scoped |
| Explicitly short-lived participant | `IHasTransientLifecycle` | Transient |

Prefer singleton for stateless, thread-safe or startup-hydrated services and
registries because it reduces allocation and GC churn. Do not promote a controller,
application service, repository or any object carrying request identity, mutable
request state, transaction state or scoped dependencies to singleton. The lifetime
marker and dependency graph decide; the singleton preference is a north star, not a
license to create captive dependencies.

Do not hand-register a service when the established contract-based discovery covers
it. If a service is not discoverable, verify its lifecycle marker, eligible assembly
scope, public construction requirements and startup diagnostics before adding an
explicit registration.

## Horizontal flows

Browse/select, submit, assess/recommend/escalate/approve and publish/maintain are flow candidates. They may consume several slices and must not be forced into CRUD operations. Document their state transitions, permissions, transaction boundaries, audit effects and failure paths before adding orchestration.

## Cross-cutting bindings

- EF schema is fluent and belongs in the persistence infrastructure boundary.
- The concrete web boundary is the applicable `AppInterfaces.REST` project; web transport concerns must not leak into Application or Domain contracts.
- Reflection-based discovery is preferred where the existing convention supports it; startup registrations must remain deterministic and observable.
- Structural model interfaces are used when they express a capability or generic infrastructure contract, such as identity, title, description, lifecycle or classification. They are not marker interfaces added without a consumer.
- BASE enum and persisted reference-data rules are stricter than the portable guidance; follow the rules in `.github/copilot-instructions.md` and the linked architecture documentation.

## Cross-LDM contract stability

Any type, route, permission key, or namespace that another LDM's assembly already references (via `ProjectReference`, a consumed DTO, an Application-layer contract, or a shared route/permission constant) is a public contract from that LDM's point of view. Renaming, moving, or removing it is a breaking-change conversation, not an ordinary edit — regardless of whether the change originates from new feature work, a refactor, or a directory/namespace cleanup pass. Before making such a change, find every consumer across the whole repository.

Because every LDM lives in this same repository and is wired together with `ProjectReference` rather than a published, independently-versioned package, the default mechanism is an **atomic coordinated rename**: update the contract and every one of its in-repo consumers together in the same confirmed change, then verify with a full solution build. Do not default to an `[Obsolete]`-style deprecation path for a purely in-repo consumer — that machinery exists for consumers you cannot update atomically (a published, externally-versioned package, or a genuinely separate deployable outside this repository), not for another LDM submodule you can already see and rebuild. Confirm the rename and its full consumer list with the person requesting the change before applying it; do not silently rename something else already depends on just because the rename is locally correct.

## Startup and discovery bindings

### Current discoverable-definition contract names

Use the live BASE contracts before using names from older architecture papers. The
current code uses `IDiscoverableDefinition` for individual singleton definitions and
`IDiscoverableDefinitionGroup` for grouped definitions. The specialised group
contracts are `IConfigurationsGroup`, `ISettingsGroup`, `IPermissionsGroup`,
`ICapabilitiesGroup`, `INotificationsGroup` and `IDefaultRolePermissionGrants`.

Some older design material proposes names such as `IDiscoverableDefinitionObject`
and `IPermissionConfigurationObject`; those are not the current BASE runtime
contracts. Do not introduce them as a parallel hierarchy without an explicit
architecture decision and migration plan.

The current BASE family mapping is:

| Portable purpose | Current BASE contract or metadata | Runtime destination |
| --- | --- | --- |
| Individual discoverable definition | `IDiscoverableDefinition`; examples include `IScheduledEvent`, `IShortIntervalJob`, `ICapability`, `IMetric`, `IStatSignal`, `IAlertPolicy`, `IComponentLicense`, `IAcknowledgement`, `IStandard`, `ITechnology`, `IPattern` and `ISmokeTest` | Family-specific singleton registry |
| Discoverable definition group | `IDiscoverableDefinitionGroup`; specialised by `ICapabilitiesGroup`, `IConfigurationsGroup`, `ISettingsGroup`, `IPermissionsGroup`, `INotificationsGroup` and `IDefaultRolePermissionGrants` | Family-specific discovery, provider, registry or seeding pipeline |
| Host configuration group | `ConfigurationsGroupDescriptionAttribute` and `ConfigurationPropertyDescriptionAttribute` | Hydrated singleton configuration object and configuration metadata registry |
| User/manageable settings group | `SettingsGroupDescriptionAttribute` and `SettingPropertyDescriptionAttribute` | Settings definition provider and persisted settings catalogue |
| Programmatic settings declaration | `IHasModuleSettingsDeclaration` | Same settings definition provider and catalogue |
| Permission group | `PermissionsGroupDescriptionAttribute` and `PermissionDescriptionAttribute` on public constant fields | Permission registry and persisted permission catalogue |

The configuration and settings attributes are not interchangeable. Configuration
groups bind host values; settings groups describe managed setting definitions. The
permission description attribute applies to constant fields, not configuration
properties. Preserve these differences when adding a new discovery family.

Map the portable startup participant categories to the existing BASE mechanisms only after applying the purpose and lifecycle rules in [Startup and discovery](../../DELIVERY.GUIDANCE/agents/conventions/foundations/startup.md):

| Portable purpose | BASE binding |
| --- | --- |
| Typed configuration participant | `IConfigurationObject` and its configuration-source specialisations |
| Stateful registry service | `IHasRegistryService` and the relevant registry implementation |
| Module lifecycle initialiser | `IModuleAssemblyInitialiser` and `ModuleAssemblyInitialiserBase` |
| Schema/model definition participant | `IEFSchemaTypeConfiguration<T>` or the current `IEntityTypeConfiguration<T>` migration seam, applied by the persistence model builder |
| Service registration/configuration contributor | `IServiceConfigurer` |
| Object mapping contributor | `IObjectMap<TFrom, TTo>` and `ObjectMapBase<TFrom, TTo>` |
| Runtime external seeding participant | `IModuleSeedingInitialiser` |
| Middleware pipeline participant | `IHasMiddleware` and `MiddlewarePipelineComposer` |
| Explicit discovery exclusion | `ExcludeFromDiscoveryAttribute` |
| Startup diagnostics registry | `IStartupDiagnosticsRegistryService` and its structured phase records |

The reusable Sys host lifecycle now discovers module assemblies, groups and orders them, collects participants into `ModuleConfigurationBag`, invokes before-build initialisers, builds the application, ensures schemas before database-dependent after-build hooks, then runs ordered service configuration and runtime seeding before final middleware readiness. `App.Host` invokes `App.Modules.Sys.Infrastructure.Web.Startup.SysHostStartupOrchestrator` and retains only host-specific preflight, persistence-boundary composition, policy callbacks, and failure-artifact handling. Preserve that lifecycle dependency when changing startup. Do not treat the local type names as the portable definition, and do not add a new marker when an existing capability contract already expresses the responsibility.

## Directory and namespace bindings

Read `./base-directory-namespace-conventions.instructions.md` before moving, renaming, or scaffolding files across `Domains/{Domain}/` folders, or when `RootNamespace` and physical layout disagree. The portable [holistic development architecture](../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md) defines why those boundaries exist.

## Exceptions

Record a deliberate deviation in the relevant BASE documentation or decision record. Do not silently introduce a new slice shape, repository access path, startup registration mechanism or persistence convention.
