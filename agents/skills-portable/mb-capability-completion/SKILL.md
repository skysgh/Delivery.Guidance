---
name: mb-capability-completion
description: "Complete and review an MB capability: startup discovery, lifecycle, configuration, mappings, attribution, maintainability comments, focused tests, builds, migrations and operational evidence."
argument-hint: "Describe the completed capability and its validation evidence"
user-invocable: true
---

# MB capability completion

Use after the compatible implementation batch is complete. A capability is not
done because its code compiles; its boundaries, discovery, security, evidence
and failure behaviour must be reliable.

## Discovery and lifecycle

Use the platform's scoped, deterministic discovery mechanism for contract-bearing
participants. Verify discovery scope, lifecycle/lifetime, ordering, duplicate
handling, activation failures, required versus optional degradation and startup
diagnostics. A discovered type that is never invoked is not implemented.

Check every applicable schema, map, service, registry, configuration/settings
group, permission, middleware, initializer and seeder participant. Readiness
must wait for required phases and identify failures.

## Attribution and maintainability

Search for the platform's component-license, acknowledgement and copyright
contracts for every third-party library, asset, provider, icon, font, dataset
or copied implementation. Add the required metadata and legal catalogue entry.

Every authored production type and meaningful public/protected member needs
accurate XML documentation. New or changed boundaries need teaching remarks
covering objective, data flow, ownership, invariant and rejected alternatives.

## Validation gate

Run, in increasing scope:

1. diagnostics, formatting and static contract checks;
2. focused unit/integration/endpoint tests;
3. affected project or LDM build with warnings as errors;
4. migration/model checks when persistence changed;
5. startup/discovery/readiness checks;
6. repository-required full build and quality tests; and
7. final diff review for drift, duplication, raw persistence access, generated
   artefacts, missing documentation, missing attribution and unrelated changes.

Collect the complete failure set before a consolidated repair pass. Report what
was validated, what was blocked and every deliberate deferral.
