---
name: mb-cleanup-frontend-theme
description: 'Make frontend styling independent of a concrete visual theme provider through semantic tokens, adapters, scoped overrides, accessibility checks and coupling guardrails.'
argument-hint: 'Name the client project, theme provider, styling surface or files to review'
user-invocable: true
---

# Clean Up Frontend Theme Independence

Use this workflow when frontend components currently depend on a concrete
visual theme implementation or when a client must support workspace-scoped
theme selection without rewriting component code.

## Core architecture

The selected visual theme is a provider. Shared frontend code consumes the
provider-neutral token contract:

```text
theme provider -> provider adapter -> shared semantic tokens -> components
```

A provider such as Velzon, Material or a project-specific theme may seed the
shared tokens. The provider name is an implementation detail of the adapter,
not the vocabulary of shared components.

Keep these responsibilities separate:

- **Token contract:** semantic colours, surfaces, borders, typography,
  geometry, focus and state roles.
- **Provider adapter:** maps one implementation's variables and defaults to the
  shared token contract.
- **Theme runtime:** applies the resolved token set and light/dark mode at the
  document boundary.
- **Scope resolver:** applies validated workspace/user overrides through the
  existing settings and named broker path.
- **Components:** consume shared tokens and never fetch settings, calculate
  contrast or read provider variables.

Do not solve theme independence with a mechanical global search-and-replace.
Classify vendor/theme/reference files separately from reusable application
surfaces before migrating.

## Mandatory audit

1. Inventory provider variables, hard-coded colours/fonts, runtime CSS writes,
   light/dark selectors and theme services.
2. Classify each use as shared application code, provider adapter, vendor
   integration, reference/demo or deliberate exception.
3. Identify the existing typed settings and registered broker path for scoped
   theme selection. Do not create a second settings registry or let a
   component call `HttpClient`.
4. Define semantic roles before migrating consumers. Brand/control tiers must
   not silently become text hierarchy; alert colours must remain state roles.
5. Add a deterministic diagnostic that reports new provider-token use outside
   approved adapter/theme/reference paths.

## Token and adapter rules

- Use provider-neutral names such as `--base-*` or the host project's
  equivalent, not `--velzon-*`, `--material-*` or another vendor vocabulary in
  shared code.
- Keep light/dark values explicit and readable, with validated fallbacks.
- Resolve contrast, focus and derived emphasis centrally.
- Accept structured token values only. Reject arbitrary CSS strings, URLs,
  HTML, unvalidated font declarations and caller-controlled style fragments.
- Preserve compatibility aliases inside the provider adapter when vendor
  widgets still require them.
- Keep CSS custom properties at the theme boundary; do not calculate them
  independently in each component.
- Prefer a small semantic token set over exposing every vendor CSS property.

## Workspace and settings rules

Workspace theme selection and overrides are settings data, not an authorisation
source. Read them through the existing registered source/broker conventions.
The runtime resolver owns precedence, validation, fallback, provenance and
reset behaviour. Presenters, Players, pickers and ordinary components never
fetch, save or persist theme data directly.

If the required settings contract is absent, pause implementation and design
the reusable settings/source capability before adding a client-only store.

## Angular and React checks

- Keep components thin and consume shared tokens through styles or typed
  presentation inputs.
- Do not add a theme-specific branch to every component.
- Do not use hard-coded colours, fonts, radii, shadows or vendor variables in
  reusable component styles.
- Keep provider-specific selectors in adapter/theme-owned styles.
- Verify keyboard focus, high contrast, reduced motion, zoom/reflow and
  light/dark readability.
- Test invalid settings, provider failure, mode switching, workspace override
  precedence and restoration of the prior mode.
- Preserve the existing broker, Presenter, Player and VDL ownership boundaries.

## Required teaching comment

Every new token contract, provider adapter or runtime boundary needs a concise
comment or TSDoc explaining:

- the user/system objective;
- the provider -> adapter -> token -> component data flow;
- ownership of settings, mapping, contrast, state and rendering;
- the invariant that components do not consume provider variables directly;
- the rejected alternative of spreading vendor variables through the client.

## Completion

The cleanup is complete only when the classified inventory is recorded, shared
components use provider-neutral tokens, provider exceptions are isolated,
focused tests and accessibility checks pass, and the diagnostic prevents new
unapproved provider coupling.
