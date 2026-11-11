---
name: mb-capability-interface
description: "Build the portable public interface for an MB capability: thin REST, OData or RPC boundaries, transport contracts, routes, permissions, HTTP semantics and bounded query options without leaking domain or persistence concerns."
argument-hint: "Describe the consumer, protocol, operations and public contract"
user-invocable: true
---

# MB capability interface

Use after the application contract is defined. The interface is a protocol door,
not the owner of domain meaning, persistence queries or cross-capability flow.

## Boundary rules

- invoke application contracts, never a repository or persistence context;
- keep transport DTOs and protocol adaptation at the edge;
- use explicit routes, permissions, request/response shapes and status codes;
- translate expected validation and authorization failures through the
  established error contract;
- preserve cancellation and bounded query options; and
- keep orchestration between capabilities in a flow boundary.

For queryable endpoints, define supported filters, ordering, selection,
expansion, counts, stable paging, maximum page size, timeout and rejection
behaviour. Row visibility and classification restrictions must already be
enforced before consumer shaping.

Use the repository's established controller or endpoint contract and base
family. Do not create a transport-specific shortcut around the application
service merely because a route appears simple.

## Gate

Verify that the public contract is intentional, documented, authorized,
bounded, versionable and independent of persistence shape. Test status codes,
permissions, denied data, rejected query shapes and cancellation.
