---
name: mb-horizontal-flows
description: "Design MachineBrains horizontal flows that coordinate independent capabilities, actors, decisions and state transitions with explicit hand-offs, permissions, transactions, retries, recovery and evidence."
argument-hint: "Describe the journey, participating capabilities and desired outcome"
user-invocable: true
---

# Understand and design horizontal flows

Use this skill when a journey coordinates two or more independently meaningful
capabilities, actors, decisions, stateful steps, hand-offs, waiting or
compensation. It is portable MB guidance; repository bindings provide concrete
workflow, messaging, transaction and authorization mechanisms.

A vertical slice owns one capability. A horizontal flow coordinates slices into
an outcome. The flow must not steal the slices' data ownership, validation or
domain rules.

## Flow gate

Before implementation, record:

1. the actor or trigger and the outcome that defines completion;
2. the participating slices and the contract used at each hand-off;
3. the state transitions and decision authorities;
4. permissions, separation of duties and classification boundaries;
5. transaction and consistency boundaries;
6. idempotency keys, retries, timeouts and duplicate handling;
7. waiting, cancellation, compensation and recovery behaviour;
8. audit evidence and operator visibility; and
9. whether the work is synchronous or requires durable asynchronous execution.

Recognise the nearest recurring shape before inventing a new one:

```text
discover/select
prepare/submit
assess/decide
publish/maintain
onboard/establish
provision/fulfil
change/renew/close
import/synchronise/reconcile
report/export
notify/respond
detect/contain/recover
```

These are shapes, not generic names to force onto unrelated work. BREAD/ST may
describe one managed capability, but a submission, approval, publication,
reconciliation or recovery journey is usually a flow rather than a controller
method or a generic update.

## Ownership and orchestration

- The **slice** owns its records, rules, transitions and local tests.
- The **flow** owns sequencing, hand-offs, outcome criteria, cross-capability
  retries, coordination policy and recovery.
- A **repository** remains the authority for durable records.
- A **registry or projection** remains a derived or startup lookup structure
  unless the design explicitly establishes it as authoritative.
- A **controller** starts a flow but does not hide the orchestration in
  transport code.

Call capabilities through contracts. Do not reach into another slice's database,
repository implementation or internal state to make orchestration convenient.
If a hand-off needs a new cross-capability contract, define its meaning,
versioning and failure semantics explicitly.

## Evidence and tests

Before handing the flow to implementation, verify:

- each participating slice remains independently meaningful and testable;
- every transition and hand-off has an owner;
- duplicate delivery and retry cannot create an unintended second outcome;
- authorization is checked at the relevant resource and transition boundary;
- partial completion, timeout, cancellation and recovery are visible;
- durable work has correlation, status, retry/backoff and poison-work policy;
  and
- tests cover the happy path, denied decisions, duplicate requests, partial
  failure, retry, compensation and recovery.

Read the portable [Horizontal Flows](../../../DELIVERY.GUIDANCE/agents/conventions/capabilities/flows.md)
guidance for the catalogue and detailed rationale. This skill does not replace
slice, security, persistence, interface or operations guidance.
