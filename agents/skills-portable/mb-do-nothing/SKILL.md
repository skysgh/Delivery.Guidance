---
name: mb-do-nothing
description: 'Intentionally perform no action. Use when a no-op skill is requested or a test invocation must leave the workspace unchanged.'
argument-hint: 'Optional text is ignored.'
user-invocable: true
disable-model-invocation: false
---

# Do Nothing

When invoked, do nothing:

- Do not read, create, edit, delete, or rename files.
- Do not run commands or tools.
- Ignore any supplied arguments.
- Return a brief acknowledgement only.
