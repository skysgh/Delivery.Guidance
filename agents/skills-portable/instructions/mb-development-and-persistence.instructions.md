---
description: "MB development, dependency, mapping, persistence, build and testing conventions"
---

# MB Development and Persistence

Read this for project or assembly boundaries, dependency injection, C# implementation, object mapping, EF/schema work, migrations, seed data, build configuration, tests or documentation changes.

Start with the applicable portable code, project, testing, dependency and documentation conventions. The human implementation references include:

For the accessible explanation of the engineering concepts behind these implementation seams, read [Human Guidance](../../DELIVERY.GUIDANCE/IT/readme.md).

- [Project assemblies and namespaces](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-PROJECT-ASSEMBLIES-AND-NAMESPACES.md)
- [Service development seams](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-SERVICE-DEVELOPMENT-SEAMS.md)
- [Entity building](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-ENTITY-BUILDING.md)
- [EF schema building](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-EF-SCHEMA-BUILDING.md)
- [EF primitive usage audit](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-EF-PRIMITIVE-USAGE-AUDIT.md)
- [Enum reference data](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-ENUM-REFERENCE-DATA-CONVENTION.md)
- [Test assembly consolidation](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-TEST-ASSEMBLY-CONSOLIDATION.md)

For documentation changes, apply the portable [documentation conventions](../../DELIVERY.GUIDANCE/agents/conventions/documentation/documentation.md), especially the requirement that local file references use labelled relative Markdown links. During maintenance, scan for broken local links and file references written only inside code backticks. Resolve them where possible; otherwise record them in the repository's documentation link register.

## Boundaries and contracts

Use the portable [holistic development architecture](../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md) for LDM boundaries, project responsibilities, contract-first construction, schema extensions, mappings and vertical slice order.

Keep module ownership and assembly boundaries explicit. Higher modules should depend on lower-module public contracts rather than lower-module implementation assemblies. Application owns DTOs. Infrastructure owns persistence, vendor and framework integration.

Use existing MB capability contracts before introducing a near-duplicate. A contract must support substitution, discovery, mapping, schema, validation, policy or a meaningful generic rule. Do not create marker interfaces without a consumer.

Contract-driven design includes model and DTO vocabulary, not only services and
registries. Before adding a property, search for the existing structural contract
whose meaning matches it. If `IHasLocked` exists, do not invent `IsUnlocked`; if the
meaning is `Key`, `Name` or `Title`, use the matching contract rather than treating
those names as interchangeable. The canonical chain is the [contract-driven
architecture](../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md).

Use one type per file, traditional brace-style namespaces, explicit names and explicit braces. Keep controllers free of magic routes, permissions and numeric values by composing constants from the appropriate lower-level contract. Do not use magic strings for routes, permission keys, configuration keys, provider names, database schemas, table names, column names, cache keys or other governed vocabulary. Define each value once in the owning contract or LDM constants surface and reference it everywhere else. A literal may appear in the defining constant, migration output, test data or an explicitly documented external protocol; it must not be repeated in authored consumers.

Keep XML documentation enabled because explaining intent is part of design work, not
post-hoc ceremony. Prefer explicit, readable C# over compressed syntax or clever
abbreviations when the shorter form hides ownership, data flow or failure behavior.
If the intent cannot be stated clearly, treat that as evidence of a possible
separation-of-concerns or contract problem and resolve it before polishing syntax.

Use explicit local C# types where `var` would make the contract or dependency unclear,
and always use braces for control-flow blocks. Do not permit a one-line conditional,
loop or similar construct to omit its opening and closing braces.

Treat warnings as errors and keep validation fail-fast. Fix a warning at the change
that introduces it, or record a narrow justified suppression before proceeding. Do
not normalize a large warning backlog or add new warnings because older ones already
exist; a backlog requires a separately scoped cleanup campaign.

## Dependency injection and discovery

Prefer convention-based discovery when it is scoped, deterministic and observable. Use the existing lifecycle contract for the intended lifetime. Prefer singleton services when stateless and safe; minimise scoped services and never create a captive dependency.

Do not use service location as a substitute for an ownership boundary. Do not add a wrapper that merely renames a vendor API; add one when it owns policy, reduces coupling or makes substitution meaningful.

## Mapping

Map every source and destination property explicitly. Do not rely on automatic mapping conventions to silently map new fields. Validate mappings during startup and make the validation report available for diagnosis.

## Persistence and schema

Keep schema configuration in the persistence boundary and use the established MB schema extensions. Never call EF Core's own fluent API directly from a schema-configuration class — those calls are too simplistic and silently omit the comments, ordering, naming and indexing the framework's own extensions provide. Within that seam, resolve properties in strict priority order: the base-entity contract extension first, then other shared contract extensions the entity implements, then reference/navigation relationship extensions, and only as a last resort a `DefineXxx` primitive extension for a genuinely residual column no contract or relationship already covers. Database schema, table and field names must come from the owning LDM persistence constants, ultimately rooted in the LDM substrate/module key; do not pass raw authored literals to schema helpers. Add model-validation tests that catch missing configurations and accidental provider defaults such as `dbo`. See `IMPLEMENTATION-EF-SCHEMA-BUILDING.md` for the full phase-by-phase build order and the [contract-driven architecture](../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md) for the contract -> extension method -> schema -> mapper rationale. Do not use schema-creation shortcuts such as `EnsureCreated` in non-test code. Use migrations for development, staging and production.

When a schema audit or feature change finds hand-authored EF relationship calls (`HasOne`, `HasMany`, `HasForeignKey`, `WithMany` or equivalent) in an affected schema-configuration file, treat them as in-scope conformance defects: locate and use the applicable app-specific interface/relationship extension, repair the affected relationship before moving on, and regenerate/review the migration. Do not copy an existing raw-EF pattern merely because it is pre-existing; preserve unrelated work, but do not leave a detected affected relationship unaddressed without recording an explicit blocker or separately agreed cleanup boundary.

Reference-data enums must follow the MB enum convention and have corresponding persisted reference data. Reflection-derived seed rows must use module-scoped discovery, stable ordering and deterministic identifiers. Data that depends on external infrastructure belongs in idempotent runtime seeding, not migration model data.

Storage metadata, audit metadata and classification fields are infrastructure-managed. Do not allow callers to supply them as ordinary business input.

## Completion

A change is not complete until it is formatted, builds without warnings, has focused tests where behaviour changed, preserves the approved access path, includes required mappings and authorisation, and has no stubs or `NotImplementedException` placeholders.
