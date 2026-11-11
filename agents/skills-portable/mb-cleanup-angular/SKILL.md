---
name: mb-cleanup-angular
description: 'Audit and improve Angular component structure, templates, styles, constants, accessibility, security and tests.'
argument-hint: 'Name the Angular project, feature, component, type or files to review'
user-invocable: true
---

# Clean Up Angular Work

Use this workflow for Angular applications after applying the cross-frontend
invariants from [`mb-cleanup-frontend`](../mb-cleanup-frontend/SKILL.md).

## Component structure

- Keep a component class in a file named after its class, for example
  `hub-app-tile.component.ts` for `HubAppTileComponent`.
- Keep its template beside it as `hub-app-tile.component.html` using
  `templateUrl`.
- Keep component-specific styles beside it as `hub-app-tile.component.scss` (or the project’s
  established stylesheet language) using `styleUrls` or the current Angular
  equivalent.
- Treat generic role filenames such as `tile.component.ts` as structural drift
  when they hide a named reusable component. A folder name is useful context but
  must not be the only place where the component's identity can be discovered.
  A deliberately local, non-reusable wrapper may retain a generic filename only
  with a documented reason and no conflicting reusable type.
- Do not use inline `template` or `styles` for normal production components.
  Retain them only for a documented, narrowly justified exception such as a
  deliberately minimal structural component.
- Do not create an empty stylesheet solely to satisfy the pattern; components
  without component-specific styles may omit it.
- Keep one primary Angular component, directive, pipe, service or other reusable
  entity per file. Move unrelated declarations into their own matching files.

Angular’s compiler should assemble these source files into the browser bundle; the
separate files are a source-maintainability boundary, not separate runtime pages.

## Additional checks

- Replace route fragments, event names, storage keys, CSS class names, labels and
  other repeated literals with constants or typed contracts owned at the narrowest
  reusable boundary.
- Replace list-choice `<select>`/combobox templates with the BASE panel picker over a registered source (`app-source-picker-field` or the Formly `source-picker` type, configured by a source key); see [BASE client selection controls](../../instructions/base-client-selection-controls.instructions.md).
- Keep templates semantic, accessible and free of business orchestration.
- Keep component styles scoped to the component unless a shared theme or design
  token explicitly owns them.
- Preserve Angular dependency-injection, lifecycle, change-detection and signal
  semantics while restructuring files.
- Apply the interface-first rules from
  [`mb-cleanup-frontend`](../mb-cleanup-frontend/SKILL.md): type `@Input()`/`input()`
  properties, signals, injected services and registry lookups by the narrowest
  `IHasX` or role interface, and provide services through abstract
  classes/injection tokens of their role interface so implementations are
  substitutable.
- Flag long components. If a class, template or stylesheet is too long to read in one
  pass, split it into child components, directives, pipes, composed services or
  shared presentational pieces, keep each with its own matching files, and lift
  reusable pieces up to a shared boundary. Move business orchestration out of the
  component into services; move repeated template fragments into components or
  `ng-template` contracts.
- Check role contracts: every base class implements a role interface (marker at
  minimum), and consumers and injection tokens use the interface, not the base class.
  Palette-item, read-only/write Player variants, and
  Coordinator/Player/Presenter classes must carry their interface and extend their
  base (`SurfaceCoordinatorBase`, `SurfacePlayerBase`, `SurfacePresenterBase`), per
  the role-contract rules in `mb-cleanup-frontend`.
- Keep Angular code a thin shell: move logic that does not need decorators, DI or
  signals into plain TypeScript so it is reusable from another framework.
- Component SCSS uses theme design tokens (CSS custom properties from the theme layer,
  for example under `site.themes/`) instead of hard-coded colours, spacing, fonts,
  radii or shadows, and avoids `::ng-deep`, `!important` and selectors tied to a
  specific theme's or third-party library's markup. See the theme-able visuals rules
  in `mb-cleanup-frontend`.
- Prefer `ChangeDetectionStrategy.OnPush` and signals. Use `@for` with a meaningful
  `track`, and end subscriptions with `takeUntilDestroyed`, the `async` pipe or
  signals so none leak. Lazy-load feature routes.
- Add TSDoc to shared contracts and base classes, replace type/key `switch` chains
  with registry lookups, and join role implementations to their shared conformance
  suite, per the corresponding rules in `mb-cleanup-frontend`.
- Templates show loading, empty and error states, use translation keys and logical
  CSS properties, and never read or write browser storage directly.
- Raise user-initiated mutations through the operation/undo pattern described in
  `mb-cleanup-frontend` rather than implementing undo inside a component.
- Validate the affected Angular project with its focused lint, type-check, test or
  build command.
