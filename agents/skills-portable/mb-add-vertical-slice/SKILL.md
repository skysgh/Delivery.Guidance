---
name: mb-add-vertical-slice
description: "Orchestrate a complete portable capability slice by routing external-provider work, backend service work and a reference frontend/data-agent demonstration to the appropriate child workflows."
argument-hint: "Describe the capability, owner, actor and expected read/write behaviour"
user-invocable: true
---

# Add a portable vertical slice

Use this as the orchestration route for a capability that crosses a public
boundary and owned state or an external effect. Decide the owner, domain,
vocabulary, source of truth and whether the work is a slice or a horizontal
flow before selecting child routes.

Route the work as follows:

1. [`mb-add-service-external`](../mb-add-service-external/SKILL.md) when a
   third-party provider is involved;
2. [`mb-add-service-backend`](../mb-add-service-backend/SKILL.md) for the
   repository, registry, application and public service boundary;
3. [`mb-add-service-frontend`](../mb-add-service-frontend/SKILL.md) after a
   verified backend read contract, unless the user specifically declines the
   reference demonstration.

Do not duplicate the child workflows. Pass their decisions forward, preserve
the database-first invariant for durable state, and make the final acceptance
check cover authorization, mapping, query limits, failure recovery, tests and
operational evidence.
