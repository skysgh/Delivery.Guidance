---
name: mb-develop-service
description: 'Develop, extend, refactor or review service-side work using the portable contract-first, DDD-aligned, vertical-slice architecture.'
argument-hint: 'Describe the service capability or change'
user-invocable: true
---

# Develop Service Work

Use this reusable workflow for service-side capabilities. It is intentionally
repository-neutral. The repository binding supplies project names, base classes,
schema extensions, discovery contracts and build commands. For a new capability,
use the focused companion skills: foundation, persistence, application,
interface and completion.

## Read First

1. [Task routes](../../../DELIVERY.GUIDANCE/agents/conventions/development/task-routes.md)
2. [Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md)
3. The applicable repository or platform binding.

## Workflow

1. Identify the concrete anchor, owning LDM and domain.
2. Search for existing contracts, base types, property vocabulary, registries,
   repositories, maps and tests before designing new types.
3. Define or update the contract first. Treat model and DTO properties as contract
   vocabulary, not as local convenience names.
4. Build the smallest complete slice through the repository or registry path that
   owns the capability.
5. Develop persistence through the contract-driven extension-method schema seam,
   then add explicit mappings and provider-translatable projections.
6. Add authorization, classification, audit, lifecycle, failure and operational
   evidence as part of the slice.
7. Complete the compatible implementation batch, then run its named validation
   gate: focused tests, the affected-project build and, at the final boundary,
   the repository's full required build. Do not compile or test after every file
   or sub-step merely because it changed. Prefer one invocation that reports
   multiple failures; repair the batch's known failures together and rerun only
   after that consolidated repair pass.

## Companion skills

- [MB capability foundation](../mb-capability-foundation/SKILL.md)
- [MB capability persistence](../mb-capability-persistence/SKILL.md)
- [MB capability application](../mb-capability-application/SKILL.md)
- [MB capability interface](../mb-capability-interface/SKILL.md)
- [MB capability completion](../mb-capability-completion/SKILL.md)
- [MB security and data](../mb-security-and-data/SKILL.md)
- [MB startup and discovery](../mb-startup-and-discovery/SKILL.md)
- [MB horizontal flows](../mb-horizontal-flows/SKILL.md)
- [MB maintainability review](../mb-maintainability-review/SKILL.md)

## Batch-first execution

Treat contract, model, persistence, mapping, authorization and registration
work that shares one ownership boundary as a validation batch. While editing,
use language-service diagnostics, formatting, static API-shape checks and local
reasoning. Defer compilation, migrations, runtime checks and broad tests until
the batch is structurally complete and the command has a specific question to
answer. Split early only for an ownership, security, lifecycle or destructive
action boundary; do not split merely to create more progress prompts.

When a late gate fails, collect its complete failure set before editing. Classify
all failures attributable to the batch, make one safe consolidated repair pass,
then rerun the same gate. Continue through as many independent compatible
phases as the plan permits instead of stopping for an interim status response.

## Pushback Rule

Do not silently accept a request that bypasses ownership, weakens security, creates
a duplicate contract, invents a second property vocabulary or turns a registry
into a repository. State the consequence and the stronger alternative before
implementing a deliberate deviation.