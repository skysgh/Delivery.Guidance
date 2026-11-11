---
name: mb-cleanup-dirs-and-namespaces
description: 'Audit physical project, folder and namespace alignment against the portable LDM and contract-before-implementation architecture.'
argument-hint: 'Name the LDM, project or directory tree to audit'
user-invocable: true
---

# Clean Up Directories and Namespaces

Use this reusable structural workflow before applying repository-specific folder
rules.

## Read First

Read [Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md),
[Projects](../../../DELIVERY.GUIDANCE/agents/conventions/development/projects.md),
the repository binding and the [Agent Workflow](../../../DELIVERY.GUIDANCE/agents/conventions/documentation/agent-workflow.md).

## Audit

Check that each type has one coherent path:

```text
LDM -> project responsibility -> namespace -> Domains/{Domain}
     -> purpose category -> contract -> Implementations/
```

Check physical ownership, namespace alignment, contract-before-implementation
placement, singular/plural category names, repository ports versus implementations,
schema and seeder locations, and assembly-boundary consequences.

Report every finding with current location, target location, reason, risk, consumers
and validation. Confirm cross-assembly moves, public contract changes, migration
changes and discovery changes before applying them.