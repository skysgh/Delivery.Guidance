---
name: mb-data-agents
description: "Design contract-based data agents for MachineBrains clients: named sources, one broker boundary, queryable reads, Players, Presenters, selection controls, authorization and local/remote substitution."
argument-hint: "Describe the data a client needs to browse, read, choose or save"
user-invocable: true
---

# Build contract-based data agents

Use this skill when a client or presentation surface needs to browse, search,
load, choose, create, edit, delete or invoke actions on data. It is portable MB
guidance; repository bindings provide concrete broker registries, agent names,
Presenters, Players and transport adapters.

The key idea is that a client consumes a **named capability**, not an address,
HTTP client or implementation class.

## The data path

Use one registered source key and one broker boundary:

```text
Presenter / picker
  -> named source key
  -> broker
  -> local source or server contract
  -> query/read/write result
  -> Player or renderer
```

The same contract should work for a small local vocabulary and a remote
server-backed collection. The caller should not need to know where the data
lives.

## Ownership rules

- **Presenter** owns how a collection is browsed or shown; it emits a source
  key and selected identity but never fetches, saves or authorizes.
- **Player** owns one record's read/edit/add lifecycle and emits a save intent;
  it does not own collection state or call an endpoint.
- **Broker/data agent** owns named list, load, save, delete and action operations,
  endpoint/store mapping and client-side authorization handling.
- **Source** owns search, filtering, ordering and paging; the source performs
  those operations rather than returning an unbounded page for the caller to
  re-implement.
- **Server** remains authoritative for authorization, visibility, validation
  and durable state.

There is one registry for named data capabilities. Do not create a second
read-only registry beside the broker registry merely because a source is
currently read-only.

## Contract gate

Before implementation, record:

1. the logical source key and record/type key;
2. list, load, save, delete and named-action operations;
3. query shape, paging and error semantics;
4. authorization and principal/workspace scope;
5. local versus remote source behaviour;
6. Player, Presenter, picker and renderer responsibilities; and
7. migration or replacement steps if a direct-fetch path already exists.

Never put an address, endpoint URL or component class in a published definition.
Never add a drop-down or combobox for a list choice when the platform's
panel-based picker contract applies.

## Evidence and tests

Verify that:

- every data operation names a registered source key;
- no Presenter, Player or picker calls an HTTP client or endpoint directly;
- local and remote sources answer the same bounded query contract;
- loading an identity uses load-by-id rather than fetching the whole list;
- unknown identities fail visibly rather than disappearing;
- authorization and server-side validation are preserved;
- search and paging reach the source; and
- any replaced direct-fetch or parallel registry path is deprecated, migrated,
  tested and deleted with its stale documentation.

Read the portable [Named Data Access](../../../DELIVERY.GUIDANCE/agents/conventions/development/named-data-access.md)
guidance for the governing rationale. This skill does not replace backend
queryability, security, frontend framework or completion guidance.
