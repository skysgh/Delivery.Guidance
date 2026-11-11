---
name: mb-audit-database-schemas
description: 'Find and correct EF Core schema defects, especially ignored foreign keys and shadow relationships where FK-named properties coexist with matching Id properties. Use when generated migrations contain unexpected shadow columns or relationships behave incorrectly.'
argument-hint: 'Name the module, entity, persistence project or suspicious migration to audit'
user-invocable: true
---

# Audit Database Schemas

Use this workflow to diagnose schema/model drift before consolidating migrations
or resetting a development database. The `FK...` plus matching `...Id` pattern is
a high-value tell, not proof by itself: establish the relationship and generated
schema before changing code.

## Read First

Read [Task routes](../../../DELIVERY.GUIDANCE/agents/conventions/development/task-routes.md),
[Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md),
the applicable persistence binding and
[`mb-consolidate-database-migrations`](../mb-consolidate-database-migrations/SKILL.md).

## Procedure

1. Identify the owning DbContext, entity/persistence model, schema configuration,
   migration assembly and database. Inspect the entity, navigation properties,
   structural contracts and fluent configuration together; do not diagnose from
   a property name alone.
2. Search the model configuration, model snapshot and generated migrations for
   properties ending in `FK` or `_FK` and for a corresponding property ending in
   `Id`. Compare their CLR types, nullability, navigation and intended principal.
   Also inspect EF model debug output or the provider schema for duplicate,
   unexpected or nullable shadow columns.
3. Confirm the defect with evidence: the intended FK property is not selected by
   the relationship, the migration creates a second shadow FK column, the
   generated `AddForeignKey` targets the wrong column, or the database constraint
   does not match the domain relationship. Do not “fix” a legitimate pair without
   this evidence.
4. Correct the relationship in the owning persistence schema configuration using
   the repository's app-specific schema extension methods without exception.
   Schema definitions must apply extensions in this order: contract-based
   extensions on the object first; app-specific primitive-property extensions
   only for values not covered by a contract; then app-specific relationship
   extensions. The relationship extensions must coordinate the FK, index,
   navigation/cardinality and delete behavior. Do not call EF Core's fluent API
   directly from a schema definition; EF-provided methods may only be called
   inside the app-specific extensions that coordinate the complete purpose.
   Keep the model and schema configuration responsible for persistence; do not
   add persistence workarounds to controllers, application services or DTOs.
5. Rebuild the affected project and generate a disposable validation migration or
   inspect the model diff. Verify that the intended FK property is used, the
   shadow property/column is gone, and the generated constraint and index are
   correct. Remove only disposable validation output; retain an intentional
   migration through the migration workflow.
6. If the correction changes an existing development schema, invoke
   [`mb-consolidate-database-migrations`](../mb-consolidate-database-migrations/SKILL.md).
   Its backup step is mandatory **before** dropping the database or deleting the
   old migration chain. Rebuild one initial migration per DbContext and re-check
   the generated schema after applying it.
7. Report each finding with entity, navigation, intended FK, evidence of the
   shadow relationship, changed configuration, migration result and focused
   validation. Leave ambiguous relationships as findings requiring a design
   decision rather than guessing.

## Hard Stops

- Do not infer a schema defect solely from an `FK` suffix.
- Do not use EF Core fluent/schema methods directly in a schema definition,
  even when the direct call appears to work. Route them through the established
  app-specific contract, primitive or relationship extension method.
- Do not use a controller, application service or direct `DbContext` call to
  compensate for an incorrect relationship mapping.
- Do not drop a database, delete migrations or reset a migration history before a
  verified backup; use the consolidation workflow for that operation.
- Do not accept a green build if the generated migration still contains the
  unexpected shadow FK or mismatched constraint.
