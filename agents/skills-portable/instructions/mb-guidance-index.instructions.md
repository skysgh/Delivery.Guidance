---
description: "MB guidance routing for platform architecture, slices, flows, startup, security, persistence and development"
---

# MB Guidance Index

Read the portable guidance first: `../../DELIVERY.GUIDANCE/AGENTS.md` and the applicable documents selected by `../../DELIVERY.GUIDANCE/agents/conventions/readme.md`.

This directory contains the MachineBrains platform layer. It explains how the portable patterns are normally expressed in MB. It may name MB-wide contracts, but it must not define BASE-only project or assembly details.

For the accessible human explanation of the portable concepts, read [Human Guidance](../../DELIVERY.GUIDANCE/IT/readme.md) before the precise MB instructions. The human route explains the problem and examples; this layer supplies MB contract vocabulary and routing.

Read only the MB convention relevant to the task:

- [MB slices and flows](./mb-slices-and-flows.instructions.md) for controllers, application services, repositories, DTOs, state transitions, permissions and cross-capability orchestration.
- [MB startup and discovery](./mb-startup-discovery.instructions.md) for startup, configuration, registries, reflection, schema discovery, middleware, seeding and lifecycle participants.
- [MB security and data](./mb-security-and-data.instructions.md) for identity, cookies, authorisation, classification, auditability, privacy and data access.
- [MB development and persistence](./mb-development-and-persistence.instructions.md) for project boundaries, dependency injection, mapping, EF/schema rules, enums, build discipline and testing.
- [BASE implementation bindings](./base-architecture-bindings.instructions.md) when the task needs concrete BASE classes, assemblies, namespaces or local deviations.
- For RemoteAgent ETL work, use the locked [RemoteAgent ETL implementation plan](../../DOCUMENTATION/04.Architecture/04.Discussions/IMPLEMENTATION-PLAN-REMOTE-AGENT-ETL.md) and its security/operational handoffs as the delivery route; preserve the outbound-only, signed-request, short-lived-lease and canonical-execution-history invariants.
- [BASE client data access](./base-client-data-access.instructions.md) for any Angular code that retrieves, shows, chooses or saves data: everything goes by registered key through one broker (`UniversalBrokerRegistry`); Presenters and Players never fetch or save; there is one registry (the old read-only data-source registry was removed); when replacing a parallel path, deprecate, prove, migrate, then delete it and its notes.
- [BASE client selection controls](./base-client-selection-controls.instructions.md) for any Angular UI that chooses a value from a list: no `<select>`/combobox, use the panel picker over a registered data source (create the source if missing; pause for backend wiring if it needs the server).
- [BASE client panel surfaces](../../../../.github/instructions/base-client-panel-surfaces.instructions.md) for any right-side panel: one Auxiliary Surface frame, one lifetime and owner-supplied action data; no handwritten panel chrome.
- [BASE client Inspector forms](../../../../.github/instructions/base-client-inspector-forms.instructions.md) for Inspector or right-panel edit forms on VDL surfaces: YAML-authored VDL through the record-bound Form Player; no hand-written form composition.
- [BASE backend stability](./base-backend-stability.instructions.md): standing top background task for every session. The backend stops with no explanation (suspected sleep/lid close). If it is stopped, start it first and keep the evidence; read this when touching hosting, startup, background services or the `Start:Backend` task.
- [BASE directory and namespace conventions](./base-directory-namespace-conventions.instructions.md) when moving, renaming or scaffolding files across `Domains/{Domain}/` folders.

Human-readable rationale and worked implementation references live in [the documentation repository](../../DOCUMENTATION/). Agent instructions are routing and operational rules, not a duplicate architecture book.

When editing documentation, apply the portable [documentation conventions](../../DELIVERY.GUIDANCE/agents/conventions/documentation/documentation.md), including labelled relative links, broken-link maintenance and the unresolved-link register.

## Precedence

1. Security and safety requirements.
2. Applicable portable guidance.
3. Applicable MB convention.
4. BASE implementation binding.
5. Established local pattern.
6. Immediate user request.

If a BASE implementation conflicts with an MB convention, record the deliberate deviation rather than silently redefining the MB pattern.
