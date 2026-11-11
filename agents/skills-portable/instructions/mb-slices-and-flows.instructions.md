---
description: "MachineBrain (MB) slice and flow conventions with platform contracts and implementation routing"
---

# MB Slices and Flows

Read this for controllers, application services, repositories, DTOs, state transitions, permissions, mappings, end-to-end capabilities or orchestration across capabilities.

Start with the portable rules:

- [Holistic development architecture](../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md)

- [Portable vertical slices](../../DELIVERY.GUIDANCE/agents/conventions/capabilities/slices.md)
- [Portable horizontal flows](../../DELIVERY.GUIDANCE/agents/conventions/capabilities/flows.md)
- [IQueryable and governed queryability](../../DELIVERY.GUIDANCE/agents/conventions/foundations/iqueryable.md)
- [API access architecture](../../DOCUMENTATION/04.Architecture/ARCHITECTURE-API-ACCESS-PATTERN.md)

## MB access path

The standard MB service path is:

`Interface controller -> Application service -> Repository -> DbContext`

Controllers expose transport contracts and invoke application services. Application services own use-case orchestration, DTOs, validation, authorisation composition and projection. Repositories own governed persistence access and expose `IQueryable` surfaces where queryability is required. No controller or application service bypasses the repository boundary with direct `DbContext` access.

The queryable surface is a deliberate MB capability, not an accidental leak of EF entities. The repository owns visibility and persistence restrictions; the application service projects to an intentional DTO and composes the use-case query; the controller applies transport and cost limits. Mapping is part of the security and evolution boundary. Read the portable [queryability guidance](../../DELIVERY.GUIDANCE/agents/conventions/foundations/iqueryable.md) before changing this path.

This repository path is different from the registry path. Use a registry for a
stateful singleton of definitions or providers hydrated during startup from
configuration, database state or both. The registry owns lookup and lifecycle; it
does not replace the governed repository query path.

## MB contract vocabulary

Use an existing contract before creating a near-duplicate:

| Responsibility | MB contract or mechanism |
| --- | --- |
| Read application capability | `IReadAppService<TReadDto>` |
| Stateful CRUD application capability | `ICrudStateAppService<TReadDto, TCreateDto, TUpdateDto>` |
| Governed repository read | `IReadRepository<TEntity>` |
| Stateful repository operations | `ICrustStateRepository<TEntity>` |
| Stable identity | `IHasGuidId` or the applicable identity contract |
| Stable key | `IHasKey` |
| Title | `IHasTitle` |
| Description | `IHasDescription` |
| Combined title and description | `IHasTitleAndDescription` |
| Entity/DTO mapping | `IObjectMap<TFrom, TTo>` or the established mapping abstraction |
| State transition metadata | `StateTransitionDefinition` |
| State transition request | `StateTransitionRequest` |
| Controller discovery | the established controller capability/lifecycle contract |
| Application-service discovery | the established application-service capability/lifecycle contract |
| Repository discovery | the established repository capability/lifecycle contract |

Concrete controller, application-service and repository base classes are implementation bindings. Read `base-architecture-bindings.instructions.md` before selecting one.

## Common MB slice families

Treat these as recurring pattern families, not automatic requirements:

- managed item with read/create/update/state transition;
- simple reference or definition item;
- browse/search projection;
- relationship or assignment;
- settings/configuration item;
- provider/catalogue item;
- audit, history or diagnostic read;
- external resource or media capability;
- permission and access-definition capability.

For each slice, identify its stewarding boundary, external contract, application operation, domain rule, repository policy, persistence effect, mapping, permission, audit event, failure path and focused tests. Do not block the design on identifying a particular person.

## Common MB flow families

Flows coordinate slices and must not be disguised as CRUD:

- browse and select;
- prepare and submit;
- assess and recommend;
- escalate and decide;
- approve and publish;
- assign and reconcile;
- configure and activate;
- import, validate and apply;
- request, authorise and deliver.

A flow must state its actor, participating slices, state transitions, transaction boundaries, idempotency, permissions, audit effects, failure paths and recovery behaviour. Keep reusable capability in the slices; put cross-slice orchestration in the flow boundary.

## Implementation routing

For detailed human guidance, use:

- [API access seams](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-API-ACCESS-SEAMS.md)
- [Queryable implementation](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-IQUERYABLE-AND-QUERYABILITY.md)
- [Application-service authorisation](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-APPLICATION-SERVICE-AUTHORIZATION.md)
- [Controller security](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-CONTROLLERS-SECURITY.md)
- [Object mapping](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-OBJECT-MAPPING-AND-AUTOMAPPER.md)
- [Sharing and visibility](../../DOCUMENTATION/06.Development/02.Service/03.Implementations/IMPLEMENTATION-SHARING-AND-VISIBILITY.md)

Use the BASE binding for concrete class families and assembly locations. Do not copy those implementation details into this MB document unless they are deliberately promoted to an MB-wide contract.
