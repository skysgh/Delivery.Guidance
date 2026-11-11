---
name: mb-consolidate-database-migrations
description: 'Safely consolidate EF Core migrations for development databases. Use when pruning accumulated migrations, resetting a database, rebuilding one Initial migration per DbContext, or dropping and recreating a local database.'
argument-hint: 'Name the module, persistence project, database and DbContext to consolidate'
user-invocable: true
---

# Consolidate Database Migrations

Use this workflow only for an explicitly identified development database and its
owning EF Core DbContext. The desired result is one verified `Initial` migration
per DbContext, not one shared migration across unrelated contexts.

This is a destructive development workflow. A claim that there are no users or
that another backup exists does not waive the backup gate.

## Read First

Read [Task routes](../../../DELIVERY.GUIDANCE/agents/conventions/development/task-routes.md),
[Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md),
the applicable persistence binding and [Done](../../../DELIVERY.GUIDANCE/agents/conventions/development/done.md).
If a schema defect is suspected, invoke
[`mb-audit-database-schemas`](../mb-audit-database-schemas/SKILL.md) first.

## Procedure

1. Identify every target DbContext, persistence project, migrations assembly,
   database name and connection source. Confirm that each target is local or
   development. Refuse to drop, reset or rewrite a staging or production
   database.
2. Record the current migration list, model snapshot path, database name and
   connection target. Stop the host and any process that can hold a connection
   before destructive work.
3. **Back up the database before doing anything destructive.** Use the approved
   database tooling for the actual provider, write a timestamped backup outside
   source control, and record the exact target and result. Verify that the backup
   exists, is non-empty and passes the provider's verification or restore-header
   check. If backup or verification fails, stop immediately; do not drop the
   database and do not delete migration files.
4. After the backup gate succeeds, obtain explicit confirmation for the named
   database and DbContext. Drop only that development database, then recreate it
   through the normal application/database provisioning path. Never use an
   ambiguous connection string or an unbounded “drop all databases” command.
5. Remove the accumulated migration chain only in the owning persistence project.
   Preserve the current model configuration and snapshot intent; do not edit
   migration history to conceal an unverified model. Create one new `Initial`
   migration for each DbContext, using the repository's established migration
   naming and output conventions.
6. Apply the new migration to the recreated database through the normal design-time
   and runtime path. Confirm that the migration list contains exactly the expected
   initial migration for that DbContext and that the schema is created without
   pending model changes.
7. Build the affected persistence project, run its focused schema/migration tests,
   and inspect the generated migration for missing tables, columns, indexes,
   foreign keys, delete behavior and unexpected shadow columns. Report the backup
   location, verification evidence, database target, DbContext and validation
   results.

## Hard Stops

- Never drop first and “back up afterward”.
- Never treat Git history, a `.bak` file of source code, or an unverified existing
  backup as a database backup.
- Never prune migrations while the database still contains data that must be kept.
- Never consolidate contexts together merely because they share a module.
- Never hide a failed backup, migration application or model check behind a
  success-shaped fallback.

