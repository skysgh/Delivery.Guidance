---
name: mb-maintainability-review
description: "Review MachineBrains work for maintainability and architecture drift: ownership, folders, namespaces, contracts, comments, persistence access, cross-LDM coupling, duplication, tests and operational evidence."
argument-hint: "Describe the capability, files or change to review"
user-invocable: true
---

# MB maintainability and architecture review

Use this skill to review existing work or a completed capability. The purpose
is to preserve strong repeated patterns, not to make unrelated stylistic edits.

## Review the architecture chain

Trace:

```text
LDM -> domain -> project -> namespace/folder
  -> contract -> model vocabulary -> schema
    -> map/projection -> slice/flow -> tests/evidence
```

For each link, ask who owns the meaning, what may depend on it, what contract
is exposed, and what evidence proves behaviour and failure policy.

## Drift checks

Look for:

- types outside their owning `Domains/{Domain}/` lane;
- namespace/path mismatch;
- duplicate or inverted contracts and property vocabulary;
- domain/application code depending on transport, ORM or vendor details;
- controllers or application services bypassing repositories;
- registries used as accidental durable sources of truth;
- direct cross-LDM schema or `DbContext` access;
- raw schema primitives where a shared extension/contract exists;
- implicit or non-translatable mappings;
- unrestricted entity query exposure;
- missing authorization, classification, audit or recovery;
- missing lifecycle/discovery participation;
- absent attribution/licensing;
- undocumented public types or meaningful members;
- tests that prove type presence but not behaviour; and
- unrelated generated or formatting churn.

## Review maintainability

Comments should teach non-obvious objective, data flow, ownership, invariant
and rejected alternatives. Reuse accurate base documentation and remove stale
comments. Prefer a repeated, discoverable structure over a clever local
shortcut. Abstract only stable recurrence supported by multiple real uses.

## Gate

Report findings by boundary and severity. Do not “clean up” unrelated code.
Recommend the smallest complete repair, identify unverified assumptions and
state which focused tests, builds, migration checks or readiness checks are
needed to prove the repair.
