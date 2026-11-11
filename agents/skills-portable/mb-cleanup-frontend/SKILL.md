---
name: mb-cleanup-frontend
description: 'Audit and improve frontend structure, contracts, security, accessibility, constants, tests and framework-specific organization.'
argument-hint: 'Name the client project, feature, component, type or files to review'
user-invocable: true
---

# Clean Up Frontend Work

Use this reusable workflow for browser application cleanup. Invoke both framework
routes when their projects are present:

1. Invoke [`mb-cleanup-angular`](../mb-cleanup-angular/SKILL.md) for Angular
   applications.
2. Invoke [`mb-cleanup-react`](../mb-cleanup-react/SKILL.md) for React
   applications.

For styling cleanup or when a frontend must remain independent of its current
visual theme implementation, also invoke
[`mb-cleanup-frontend-theme`](../mb-cleanup-frontend-theme/SKILL.md). It defines
the provider-neutral token boundary, provider adapter isolation, scoped theme
application, contrast and accessibility checks, and guardrails against new
vendor-token coupling. A concrete provider such as Velzon or Material may seed
the shared tokens through its adapter; shared components must not consume that
provider's variables directly.

## Cross-frontend invariants

- Frontend production code must contain no magic strings. Every repeated,
  protocol-visible, route, event, storage, CSS, user-facing or policy value must
  be owned by a named constant, typed contract, route definition, translation
  key, configuration object or shared vocabulary at the narrowest appropriate
  reusable boundary.
- Place reusable constants at the lowest appropriate shared boundary so multiple
  components and use cases consume one definition. Do not move a value to a
  global root merely to avoid deciding its owner.
- Keep one primary reusable type, component, hook, service or other independently
  owned entity per source file, with the filename matching that primary entity.
- Do not use generic filenames such as `component.ts`, `tile.component.ts` or
  `service.ts` when the file contains a named reusable type. The folder conveys
  physical and feature context; the filename must still make the primary type
  discoverable in Solution Explorer, search results, diagnostics and refactoring
  tools.
- Frontend production code must not contain unexplained magic strings, integers,
  numbers, characters, booleans or other literals. Promote semantic values to
  named constants, typed contracts, enums, configuration, translation keys or
  policy objects at the narrowest reusable owner. Trivial language and algorithm
  values may remain inline only when their meaning is self-evident and local.
- Preserve explicit boundaries between presentation, state, client contracts,
  transport, security policy and shared utilities.
- Flag every `<select>`, `form-select` or combobox used to choose from a list as drift. Replace it with the panel picker over a registered data source per [Selection controls](../../../DELIVERY.GUIDANCE/agents/conventions/development/selection-controls.md); create the source when missing, and pause for backend wiring when the list needs the server.
- Flag any component, Presenter, Player or picker that calls `HttpClient`/an endpoint to read or save data, or any re-created parallel registry (the old data-source registry was removed), as drift. Also flag deprecated code whose consumers have all moved: it must be deleted, with its notes. All data goes by registered key through one broker per [Named data access](../../../DELIVERY.GUIDANCE/agents/conventions/development/named-data-access.md).
- Include accessibility, frontend security and focused client tests in the audit.

## Interface-first design (TypeScript)

Mirror the service-side contract vocabulary (`IHasId`, `IHasKey`, `IHasName`,
`IHasTitle`, `IHasNameAndTitle`, `IHasTitleAndDescription` and their siblings) in
the client. Code to the narrowest interface that gives the consumer what it needs;
depend on a concrete class or object type only when it removes no coupling or the
interface would lose needed functionality. Substitutability (Liskov) is the test: any
implementation of an interface must be usable by every consumer of that interface
without the consumer knowing which one it has.

- **Contracts first.** Before adding a property to a model, DTO wire type, view model
  or component input, search the shared client contracts folder (in BASE,
  `CLIENT/SOURCE/App.Service.Client.Web/src/core/models/contracts/`) and the
  service-side contracts for an existing structural interface with that meaning. Reuse
  it, extend it, or add a new small one. Do not re-declare the same property inline.
- **Small composable interfaces.** Prefer many single-concept `IHasX` interfaces
  composed with `extends` (for example `IHasNameAndTitle extends IHasName, IHasTitle`)
  over one wide interface or an anonymous object shape. Function parameters,
  component inputs, signals, registries and services should be typed by these
  interfaces rather than by a concrete model or class.
- **Marker interfaces are fine.** An interface with no members is acceptable when it
  names a concept (a capability, a category, a lifecycle) that consumers, registries
  or type guards can use. It still needs a consumer or a clear discovery purpose and a
  doc comment saying what the concept means.
- **Id, key, name and title are four different concepts.** Never blur them.
  `id` is stable identity, `key` is a stable programmatic/lookup handle, `name` is a
  short identifier-like label, `title` is the human-facing display text. Flag a
  property used as another (a `name` holding display text, a `key` used as an id, a
  `title` used for lookup) and a type that has one when the meaning is another.
- **Align vocabulary now.** Where two types express the same concept with different
  property names or shapes, rename to conform to the shared interface. This is cheaper
  before first release and before end-user data, saved state and external consumers
  exist. Check every consumer, including wire types, templates, stored preferences and
  tests, and keep client and service names in step.
- **Objects over scalars.** Where a value carries meaning beyond itself (money with
  currency, a range, a reference with id and title, a coordinate, a duration), define
  and pass a typed object with named properties instead of one or more loose scalars or
  parallel parameters. Replace long positional parameter lists and `string`/`number`
  pairs that always travel together.
- **Base interfaces and base classes for recurring roles.** Repositories, registries,
  services, brokers, presenters and players should each have a role interface and,
  where behaviour is shared, a base class. The review test is navigation: can a
  maintainer "find this interface", then "find implementations of this interface", and
  see every member of the family? If the family is scattered, introduce or complete the
  role interface/base and move shared behaviour up into it.
- **Refactor for reduction and recursion.** When two or more types, functions or
  templates repeat the same shape, extract the shared interface, generic or helper and
  delete the duplicates. Prefer one recursive/composite structure (a tree node, a
  nested definition, a repeated renderer) over parallel level-specific copies when the
  data is naturally recursive.
- **Push definitions down.** Constants, vocabularies, contracts and helpers live at the
  lowest boundary that all of their consumers share, so they are reused rather than
  copied. Move one down (towards the shared base) when a second consumer appears; do
  not park it in a global root to avoid choosing an owner.
- **Short files and composition.** A long file is evidence of missing decomposition,
  not a reason to scroll. When a component, service or module grows past what one
  reader can hold in mind, break it into smaller collaborators, child components,
  composed services and shared helpers, and lift anything reusable up the tree so other
  features can reuse it. Report files that are long, even when they hold one entity,
  with a proposed split. Do not split by line count alone: split along responsibility
  seams.

### Role contracts and discoverability by similarity

The purpose of a contract is that similar things look similar and can be found
together. The more consistently roles are marked, the more easily a maintainer (or an
agent) spots novel work where an established, tested pattern already exists.

- **Every member of a recurring role carries a role contract.** Each form
  component or other item offered in the View Designer (VDL) palette is marked with a
  palette-item contract (`IVDLPaletteItem`; a marker is enough to start, with members
  added when a consumer needs them), so "find implementations of the palette-item
  interface" lists everything the palette can offer. The catalog descriptor
  (`PaletteEntry` in `palette-catalog.ts`) extends that contract instead of standing
  alone, and the components a palette entry produces carry the matching marker.
  Descriptor and component are different things: do not mark one and assume the other
  is covered. Conform descriptor vocabulary to the shared contracts as part of this
  (for example `label` becomes `title` via `IHasTitle`, `key` via `IHasKey`).
- **Separate read-only and write capability by contract.** Where a component differs
  for a read-only Player versus a write (editing) Player, give each variant its own
  marker or capability interface so Players and registries select by contract rather
  than by component name or ad hoc flags.
- **Base classes implement interfaces.** Every base class implements its role
  interface (as `SurfacePlayerBase implements ISurfacePlayer` already does), even when
  that interface is only a marker. Consumers, registries and "find implementations of
  this interface" searches target the interface, never the base class, so a type that
  does not extend the base can still conform. A base class with no interface is drift;
  add one before the base gains a second subclass. Prefer an interface with members
  over a bare marker where a consumer needs them, because members make conformance
  checkable by the compiler.
- **Coordinators, Players and Presenters:** each is marked with its role interface
  (`ISurfaceCoordinator`, `ISurfacePlayer`, `ISurfacePresenter`) and extends the
  matching base class (`SurfaceCoordinatorBase`, `SurfacePlayerBase`,
  `SurfacePresenterBase`). A class that plays one of these roles without the
  interface and base is drift; a new role family gets its interface and base before
  its second implementation.
- **Audit by listing families.** For each role, list its implementations and compare.
  Differences without a reason are candidates for alignment; shared behaviour moves up
  into the base or a composed helper; a new component that duplicates an existing
  family member is reported as novel work to replace with the established pattern.
- Avoid inventing a second contract for a concept that already has one; extend or
  reconcile instead.
- **Registered lookup, not type switches.** A `switch`/`if` chain on a component name,
  type, kind or key that chooses behaviour or a component is drift. Replace it with a
  registry keyed by the role contract (as the surface and coordinator registries do),
  so adding a member is one registration and not an edit to every branch.

### Contract documentation

Every new or materially changed shared contract, role interface, base class, registry
or Presenter/Player/Coordinator boundary gets a concise TSDoc block beside it, written
for a mid-tier developer who has not read the architecture history:

1. **Objective:** the problem it solves.
2. **Constellation:** the neighbouring contracts and the data flow, using real type
   names.
3. **Ownership:** which layer owns data, mapping, selection, state and rendering.
4. **Invariant:** what must not happen.
5. **Alternative rejected:** only when the choice is non-obvious.

Update the comment in the same change when the contract changes; a comment describing
the old ownership is a defect. Do not write narration that restates the code.

### Typing and immutability

- No `any`. Use `unknown` and type guards at boundaries, discriminated unions instead
  of combinations of optional flags, and explicit return types on shared contracts.
- Model data as `readonly` and change it by producing new values, not by mutating in
  place. This keeps change detection predictable and makes captured snapshots for undo
  cheap and safe.

### Layering and dependency direction

- Dependencies point downwards: `core` must not import from `sites`, and feature areas
  must not import each other sideways. When two features need the same code, push it
  down to the lowest shared boundary.
- Report circular imports and barrel files that create them or hide the real owner.

### Failure and state visibility

- Every data-backed view handles loading, empty and error states explicitly. Errors
  are surfaced and logged, never swallowed or converted into a silently empty list.

### Localisation and direction

- User-facing text comes from translation keys with parameters, never concatenated
  fragments. Use CSS logical properties (inline/block start and end) so right-to-left
  locales work without overrides.

### Client-side persisted state

- Use browser storage sparingly. Never store credentials, tokens or other sensitive
  data in it (use HttpOnly cookies per the security conventions).
- Storage is acceptable as a fast cache shown until service data arrives; the service
  stays the source of truth, and cached values must be replaced or discarded when it
  responds.
- Every stored shape has a named key constant, a schema version and a safe
  discard-or-migrate path when the version differs or parsing fails. This keeps early
  renames of properties (see "Align vocabulary now") from breaking saved state.
- Access storage through one owner service, not scattered `localStorage` calls.

### Conformance tests

- For each role interface, keep one shared test suite that every implementation must
  pass (for example every `ISurfacePlayer`), so substitutability is checked rather than
  assumed. A new implementation joins the suite as part of being added.

### Framework-portable core

The client may one day pivot to another framework (for example React), so keep as
much as possible framework-free and reusable:

- Put contracts, interfaces, wire types, vocabularies and constants, brokers and
  registries, operation/undo logic, mapping and validation, and pure helpers in plain
  TypeScript with no Angular imports (no decorators, `inject()`, `Injectable`,
  RxJS-only coupling where a plain interface or promise/iterator will do).
- Keep Angular-specific code thin: components, templates, DI wiring and signal
  adapters should delegate to the plain-TypeScript core. A framework adapter is a thin
  shell over a portable core.
- When a service mixes framework glue with logic, split it: a plain class or function
  for the logic and an Angular wrapper that only provides DI and lifecycle.
- Do not build a speculative cross-framework abstraction layer. Move code to the
  portable side when you are already touching it and doing so is cheap and clear.

### Theme-able visuals

The long-term goal is for different workspaces to define their own look, and for
visual elements and their styles to be re-templated without rewriting components.

- Components own structure and behaviour; the theme owns appearance. Component styles
  must not hard-code colours, fonts, spacing, radii, borders, shadows, z-indexes,
  durations or breakpoints. Use design tokens (CSS custom properties with sensible
  fallbacks) defined by the theme layer, and add a token at the shared boundary rather
  than a literal in a component.
- Prefer semantic token names (for example surface, text-muted, accent, danger,
  spacing-step) over raw-value or brand-specific names, so a new theme re-maps rather
  than overrides.
- Make layout tolerate theme change: avoid fixed pixel sizes, assumed colour contrast,
  assumed font metrics and selectors that depend on a particular theme's markup or
  third-party class names. Prefer relative units, flex/grid, logical properties and
  stable class hooks owned by the component.
- Do not reach into another component's internals with deep selectors or `!important`
  to restyle it. Expose a token or a documented part instead.
- Third-party theme assets stay in the theme layer; components must not depend on
  them directly.
- Report hard-coded visual values and theme-coupled markup as findings; replace them
  as part of the pass when the token already exists or is cheap to add.

### Do/Undo direction

Reversible operations reduce support cost and improve adoption, so move towards them
as a general pattern whenever work already touches a mutating operation. Do not
contort code to force it.

- Model a user-visible mutation as an explicit operation object (a command) with a
  stable type key, typed payload and an `execute`/`undo` pair, run through the
  registered broker or a single operation executor, not scattered across component
  event handlers.
- Capture what `undo` needs when `execute` runs: prior value, created id, affected
  identities. Prefer inverse operations or restoring a captured snapshot, and keep the
  captured state as a typed object.
- Keep operations small, composable and idempotent where possible. A compound
  operation is an ordered list of child operations undone in reverse order.
- Keep the history (undo/redo stacks) in one owner, separate from presentation. A
  component raises an operation; it does not implement undo.
- Where true undo is not feasible (an external side effect, a destructive server
  action), say so on the operation, offer confirmation or a delayed commit window
  instead, and align with the service-side soft-delete and audit rules rather than
  inventing a client-only substitute.
- When reviewing, note mutating handlers that overwrite state with no captured prior
  value and report them as candidates; apply the pattern only where it stays simple and
  maintainable.

Maintainability is the constraint: every pass must leave the code at least as easy to
read, navigate and change as it found it, and where practical easier.

Report framework-specific findings separately. Do not apply Angular or React
conventions to another framework by analogy.
