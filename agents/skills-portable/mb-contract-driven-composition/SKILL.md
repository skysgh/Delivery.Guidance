---
name: mb-contract-driven-composition
description: "Design or review MachineBrains services, registries and domain objects around meaningful capability contracts so discovery, schema, mapping, validation, policy and presentation can compose without concrete-type coupling."
argument-hint: "Describe the service, registry or object and the capabilities other parts must consume"
user-invocable: true
---

# Build contract-driven services and objects

Use this skill before creating or materially changing a service, registry,
provider, entity, DTO, value object or other object that will be consumed by
shared infrastructure. It is portable MB guidance; repository bindings supply
the concrete interface names, lifecycle markers, discovery mechanisms and
extension methods.

The goal is not to put an interface on every type. The goal is to make stable
meaning explicit so other parts of the system can compose around contracts
instead of branching on concrete classes.

## Contract-first gate

Record:

1. the object's or service's meaning and owning boundary;
2. each consumer that needs to understand it;
3. the existing contract for each capability;
4. the invariant, preconditions, postconditions and failure/security meaning;
5. whether the contract is behavioural, structural, lifecycle-bearing or a
   public transport/application contract; and
6. how the contract will be tested and discovered, if discovery applies.

Search for existing contracts and vocabulary before adding a new one. Do not
invent a synonym for an existing key, title, enabled, identity, classification,
media or lifecycle capability.

## Object contracts

For an object, prefer narrow structural or behavioural contracts that express
stable capability. Typical consumers include:

```text
contract
  -> schema extension and database convention
  -> explicit map or provider-translatable projection
  -> automatic validation selection
  -> authorization/classification policy
  -> presenter/player or renderer selection
  -> list, picker or diagnostics metadata
```

An interface is justified when at least one consumer can enforce or compose a
real invariant. It is not justified merely to make a class look abstract.
Keep provider wire models and persistence details behind the boundary; map them
into contract-shaped models once at the owning boundary.

## Services and registries

For a service or registry:

- define the neutral contract before implementations;
- keep provider or technology details out of the consumer contract;
- identify lifecycle, ownership, lookup, duplicate and failure policy;
- use discovery when the service is an optional, modular or startup participant;
- make discovery scope, ordering, activation failure and readiness observable;
- use direct wiring when the composition graph is genuinely small and local;
- never use discovery to conceal unclear ownership or missing policy.

The service or registry must preserve the contract's semantics. A replacement
must not weaken preconditions, change security meaning, silently alter failure
behaviour or require consumers to know which implementation was selected.

## Completion evidence

Before handing the type to a vertical slice or implementation plan, verify:

- existing contract search and any deliberate new contract are recorded;
- the contract is narrow, named by meaning and implemented consistently;
- concrete-type branching is absent from shared consumers;
- schema, mapping, validation, presentation and policy consumers use the
  contract where applicable;
- lifecycle/discovery diagnostics and duplicate handling are defined where
  applicable; and
- focused tests prove the invariant and substitutability.

Read the portable [Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md)
for the governing principles. This skill does not replace persistence,
application, interface, security or completion guidance.
