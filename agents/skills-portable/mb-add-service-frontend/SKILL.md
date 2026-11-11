---
name: mb-add-service-frontend
description: "Design a portable reference demonstration for a backend service through a named data agent, with a registered source and Browse/Read or supported BREAD proof."
argument-hint: "Name the backend capability and its verified read/write contract"
user-invocable: true
---

# Add a portable service reference demonstration

Use this route after a backend service has a verified public read contract. The
demonstration explains:

- what the service is and what problem it solves;
- what the reference example adds;
- which other capabilities it supports, when any;
- which named source and record shape it demonstrates.

Build the reference demonstration unless the user specifically says not to.
Register the named data agent/source regardless of whether the service is
read-only or read/write.

Use the platform's one broker boundary. A Presenter, Player or selection
control does not fetch or save directly. The demonstration must use the
verified backend contract and must not expose provider credentials or vendor
types.

Use:

- **shortbread**: Browse/Read for a read-only or otherwise read-only surface;
- **full-BREAD**: Browse, Read, Edit, Add and Delete only when the verified
  service contract and authorization support those operations.

Never create fake disabled write actions to make a read-only service look
complete. Treat the demonstration as a real running reference example that can
be studied, replicated or moved to another product location later, not as
disposable scaffolding or an automatic production-information-architecture
decision.

Stop when the backend contract, authorization, failure representation or named
source cannot be verified.
