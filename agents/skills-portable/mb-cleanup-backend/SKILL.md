---
name: mb-cleanup-backend
description: 'Audit and improve service work for boundary, contract, vocabulary, persistence, queryability, security, lifecycle, testing and documentation drift.'
argument-hint: 'Name the LDM, project, slice, type or files to review'
user-invocable: true
---

# Clean Up Backend Work

Use this reusable workflow for backend and service cleanup. Use the repository-
specific directory cleanup wrapper when folder and namespace rules need local
binding details.

## Read First

Read [Task routes](../../../DELIVERY.GUIDANCE/agents/conventions/development/task-routes.md),
[Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md),
the applicable binding and the [Agent Workflow](../../../DELIVERY.GUIDANCE/agents/conventions/documentation/agent-workflow.md).

## Audit Categories

- boundary and dependency drift;
- duplicate, missing or stale contracts;
- property vocabulary drift, such as inverse or conflicting names;
- file/type drift: multiple independent types in one file, or a primary type whose
  filename does not match its declared name;
- one-file-per-primary-type drift: keep each independently owned class, record,
  interface, enum, DTO, mapper, service, repository, controller, schema or
  configuration type in its own source file;
- literal drift: do not leave magic strings, integers, numbers, characters,
  booleans or other unexplained literals in production code. Promote semantic
  values to named constants, typed options, enums, contracts or policy objects
  at the narrowest appropriate owner. Trivial language and algorithm values may
  remain inline only when their meaning is self-evident and they are not shared
  policy;
- incorrect service, registry, repository, map or schema ownership;
- ungoverned queryability or direct persistence access;
- nondeterministic discovery, startup or seed behavior;
- missing or stale teaching comments;
- opaque or over-compressed code whose intent, ownership or failure behavior cannot
  be understood at a glance;
- style drift: ambiguous `var`, legacy TypeScript `var`, or control-flow blocks
  without opening and closing braces;
- stubs, silent fallbacks, dead paths or untested failure behavior; and
- broken links, misplaced files or accidental generated output.

## Workflow

Start from a concrete anchor. Report findings before changing ownership, public
contracts, migrations, discovery or security behavior. Make one coherent change at
a time, update all in-repository consumers, run the narrowest focused validation,
then widen validation only after the local check passes.

### Persistence cleanup routing

When cleanup touches EF schemas, relationships, generated migrations or a
development database, invoke the focused workflows rather than improvising a
reset:

1. Invoke [`mb-audit-database-schemas`](../mb-audit-database-schemas/SKILL.md)
   first when the model or generated schema is suspicious. In particular,
   investigate `FK`-suffixed properties that coexist with matching `Id`
   properties, but require generated-model or migration evidence before calling
   that a shadow relationship.
2. Correct the fluent relationship definition and prove that the intended FK is
   selected and the shadow property is gone. Every schema definition must use
   the app-specific extension-method layer: contract extensions first, then
   app-specific primitive extensions only when required, then app-specific
   relationship extensions that coordinate FK creation, indexing, navigation
   and delete behavior. Direct EF fluent calls are forbidden outside those
   purpose-built app extensions.
3. Invoke [`mb-consolidate-database-migrations`](../mb-consolidate-database-migrations/SKILL.md)
   when pruning accumulated migrations or rebuilding a development database.
   That workflow always verifies a database backup **before** any drop or
   migration-file deletion, then creates and validates one initial migration per
   DbContext.

Do not continue a persistence cleanup after an unverified backup, failed schema
check or failed migration application. Keep the backup artifact and evidence
outside source control unless the repository explicitly owns a secure backup
location.

Do not call code bad merely because it is unfamiliar or old. Establish its owner,
consumers and runtime role first.
