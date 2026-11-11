---
name: mb-cleanup
description: 'Coordinate portable backend and frontend cleanup without changing ownership rules or hiding technology-specific checks.'
argument-hint: 'Name the project, LDM, feature, type or files to review'
user-invocable: true
---

# Clean Up MB Work

Use this skill as the cross-project cleanup entry point. It delegates to both
technology-area workflows, preserving their distinct conventions:

1. Invoke [`mb-cleanup-backend`](../mb-cleanup-backend/SKILL.md) for service-side
   code, contracts, persistence, startup, security and backend tests.
2. Invoke [`mb-cleanup-frontend`](../mb-cleanup-frontend/SKILL.md) for browser
   application code, shared client contracts, presentation structure,
   accessibility, frontend security and client tests.

Do not treat one technology area as evidence that the other is clean. Report
backend and frontend findings separately, and use the narrowest validation for
each affected project.
