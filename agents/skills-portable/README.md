# Portable guidance export library

This folder is an export library for repositories that use the portable
MachineBrains guidance. It is **not loaded by BASE**. BASE implementation
skills and instructions are authoritative for this repository.

The copies below preserve the guidance that existed at BASE commit `659c1f3`.
They are retained so the portable guidance can be given to another repository
without making `mb-*` material part of BASE's normal context.

## Maintenance rule

When a BASE skill or instruction with a library twin changes:

1. update the library twin in the same delivery batch; or
2. mark that row `pending` in the table below and explain the reason in the
   next guidance commit.

The library is not a second active implementation. A BASE change takes
precedence here; the copy exists for export and comparison.

## Sync ledger

| BASE source | Export copy | Baseline | Status |
|---|---|---|---|
| `.github/skills/mb-add-service-backend/SKILL.md` | `mb-add-service-backend/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-add-service-external/SKILL.md` | `mb-add-service-external/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-add-service-frontend/SKILL.md` | `mb-add-service-frontend/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-add-vertical-slice/SKILL.md` | `mb-add-vertical-slice/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-architecture-conformance/SKILL.md` | `mb-architecture-conformance/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-audit-database-schemas/SKILL.md` | `mb-audit-database-schemas/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-capability-application/SKILL.md` | `mb-capability-application/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-capability-completion/SKILL.md` | `mb-capability-completion/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-capability-foundation/SKILL.md` | `mb-capability-foundation/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-capability-interface/SKILL.md` | `mb-capability-interface/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-capability-persistence/SKILL.md` | `mb-capability-persistence/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-clean-single-entity-per-file/SKILL.md` | `mb-clean-single-entity-per-file/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-cleanup/SKILL.md` | `mb-cleanup/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-cleanup-angular/SKILL.md` | `mb-cleanup-angular/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-cleanup-backend/SKILL.md` | `mb-cleanup-backend/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-cleanup-dirs-and-namespaces/SKILL.md` | `mb-cleanup-dirs-and-namespaces/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-cleanup-frontend/SKILL.md` | `mb-cleanup-frontend/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-cleanup-frontend-theme/SKILL.md` | `mb-cleanup-frontend-theme/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-cleanup-react/SKILL.md` | `mb-cleanup-react/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-commit-push-repositories/SKILL.md` | `mb-commit-push-repositories/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-consolidate-database-migrations/SKILL.md` | `mb-consolidate-database-migrations/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-contract-driven-composition/SKILL.md` | `mb-contract-driven-composition/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-data-agents/SKILL.md` | `mb-data-agents/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-develop-service/SKILL.md` | `mb-develop-service/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-do-nothing/SKILL.md` | `mb-do-nothing/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-handover-create/SKILL.md` | `mb-handover-create/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-horizontal-flows/SKILL.md` | `mb-horizontal-flows/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-implementation-plan-continue/SKILL.md` | `mb-implementation-plan-continue/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-implementation-plan-create/SKILL.md` | `mb-implementation-plan-create/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-implementation-plan-show/SKILL.md` | `mb-implementation-plan-show/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-maintainability-review/SKILL.md` | `mb-maintainability-review/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-queryability/SKILL.md` | `mb-queryability/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-security-and-data/SKILL.md` | `mb-security-and-data/SKILL.md` | `659c1f3` | synced |
| `.github/skills/mb-startup-and-discovery/SKILL.md` | `mb-startup-and-discovery/SKILL.md` | `659c1f3` | synced |
| `.github/instructions/base-architecture-bindings.instructions.md` | `instructions/base-architecture-bindings.instructions.md` | `659c1f3` | synced |
| `.github/instructions/mb-development-and-persistence.instructions.md` | `instructions/mb-development-and-persistence.instructions.md` | `659c1f3` | synced |
| `.github/instructions/mb-guidance-index.instructions.md` | `instructions/mb-guidance-index.instructions.md` | `659c1f3` | synced |
| `.github/instructions/mb-security-and-data.instructions.md` | `instructions/mb-security-and-data.instructions.md` | `659c1f3` | synced |
| `.github/instructions/mb-slices-and-flows.instructions.md` | `instructions/mb-slices-and-flows.instructions.md` | `659c1f3` | synced |
| `.github/instructions/mb-startup-discovery.instructions.md` | `instructions/mb-startup-discovery.instructions.md` | `659c1f3` | synced |

The empty historical skill directories are not copied because they contain no
`SKILL.md` and are not invokable skills.

## Library-only skills

These were written here and have no BASE source, so they have no ledger row.

| Skill | Purpose |
|---|---|
| [`mb-browser-connect`](mb-browser-connect/SKILL.md) | Connect a chat thread to a browser, preferring Google Chrome, then report it |
| [`mb-browser-status`](mb-browser-status/SKILL.md) | Report the browser, tab group name and colour belonging to the chat thread |
| [`mb-dev-tunnel-summary`](mb-dev-tunnel-summary/SKILL.md) | Report whether a dev tunnel is running, publicly accessible, and at what URL |
