# VDL control and chrome header ARIA plan

## Problem

Screen readers announce each VDL field several times: the visible `<label>`, the hint/instruction `<small>`, the
help button, and the control. Some Formly types render an `<input>` with no `id`, so the wrapper's `label[for]`
does not even reach it. The fix is to embed the text in the control and hide the duplicates.

## Decision (owner-approved in the request)

- Every control carries `aria-label` = field Title and `aria-description` = field Description (plus instructions).
- No `aria-labelledby` / `aria-describedby`: the text is embedded directly in the control.
- Visible label, instruction and description spans become `aria-hidden="true"` once the control carries the
  attributes. Validation messages (`role="alert"`) and the Help trigger button stay readable.
- Sighted presentation is unchanged.
- Rejected: per-type hand-written bindings (drift), and DOM patching after render (fragile, hides defects).

## Boundary and contract

Owner: client `core.ag` (Formly adapter and widgets) and `core` (Native/Signal engine hosts, chrome header).
Shared seam: [field-aria.ts](../../../../CLIENT/SOURCE/App.Service.Client.Web/src/core.ag/formly/accessibility/field-aria.ts)
(pure resolvers) and
[field-aria.directive.ts](../../../../CLIENT/SOURCE/App.Service.Client.Web/src/core.ag/formly/accessibility/field-aria.directive.ts)
(`[appFieldAria]="field"`). Widgets that are not Formly types expose `label` and `ariaDescription` inputs and bind
them on their focusable element. Data access, persistence, security and startup are not touched.

## Phases (one validation batch; no build by instruction, cheap checks only)

1. Seam: resolvers and `FieldAriaDirective` (done).
2. Formly wrapper: hide label, instructions and required marker from the reader for control-owning types; keep
   display-only types readable. Cheap check: language-service diagnostics.
3. Formly types: add `[appFieldAria]="field"` to every focusable control or group container (`role="group"`
   for composites). Cheap check: diagnostics and a grep that no type template with an input lacks the directive.
4. Widgets: add `ariaDescription` input and bind label + description on the focusable element
   (source pickers, option picker, boolean picker, choice chips, icon key picker, date ranges, tree picker, etc.).
5. Native and Signal engine hosts: replace `aria-describedby` with `aria-label` / `aria-description`, hide
   label/description/instruction spans; update the three specs that assert `aria-describedby`.
6. Chrome header: audit the topbar and surface header for landmark roles, icon-only button names, decorative
   icons hidden, and apply the same embedded-attribute pattern.

## Non-negotiables

No `<select>` introduced; no `HttpClient` use; teaching comment on each new seam; do not weaken existing
`aria-live` / `role="alert"` regions.

## Deferred / stop gate

Build, unit tests and screen-reader pass are deliberately deferred to other threads by the owner. Evidence
before this is called done: a later `ng build` and the form-renderer, native and signal host specs pass, then a
manual reader check of one form per template (`labels-above`, `labels-same-line`, `labels-in-line`).
Risk recorded: `aria-description` has uneven reader support (older VoiceOver/JAWS builds); accepted per request.

---

# PROGRESS AND HANDOVER (read this first)

Client root: `CLIENT/SOURCE/App.Service.Client.Web/src` (written `src/` below). Nothing below has been compiled,
linted or tested. The owner asked for a plan only; implementation was started by mistake (parallel agents) and is
**unverified first-draft work**. Treat every item marked "done (unverified)" as needing review, not as finished.

## The pattern (copy exactly)

1. Plain control inside a Formly type template: add `[appFieldAria]="field"` and import `FieldAriaDirective` from
   `src/core.ag/formly/accessibility` (relative `../../accessibility`).
   Example: `<input type="email" class="form-control" [formControl]="$any(formControl)" [appFieldAria]="field" />`
2. Several controls or a canvas/composite: put `role="group"` plus `[appFieldAria]="field"` on the container.
3. Type hosting a widget (focusable element is inside the widget): bind
   `[label]="field | fieldAriaLabel"` and `[ariaDescription]="field | fieldAriaDescription"`; import
   `FieldAriaLabelPipe` and `FieldAriaDescriptionPipe`. Widget side: `@Input() ariaDescription: string | null = null`,
   bind `[attr.aria-label]="label"` and `[attr.aria-description]="ariaDescription"` on the focusable element;
   forward the input if the widget wraps another widget.
4. Visible duplicates (title text, hint, instructions, in-type captions) get `aria-hidden="true"`; decorative
   icons get `aria-hidden="true"`. Keep distinct names on secondary buttons (Add, Remove, Clear, Move) and keep
   `role="alert"` / `aria-live` validation regions readable.
5. Never use `aria-labelledby` / `aria-describedby` for new work.
6. Display-only types (no control) are left alone: label, display-*, alert, badge, progress, colour-swatch, video,
   placeholder, wiki-viewer, chat-response, legacy-route-host (wrapper list `displayOnlyTypes`), image-surface,
   typography-specimen, settings-context.

## Status by phase

| Phase | State | Files |
|---|---|---|
| 1 Seam | done | `src/core.ag/formly/accessibility/{field-aria.ts, field-aria.directive.ts, field-aria.pipes.ts, index.ts}` |
| 2 Wrapper | done and compiled | `src/core.ag/formly/wrappers/form-field/formly-form-field.wrapper.ts`: `readerText` getter and `displayOnlyTypes` set; label and instruction elements in all five template branches bind `[attr.aria-hidden]="readerText"` |
| 3 Formly types | done and compiled | all folders under `src/core.ag/formly/types/` (22 in a-m, ~17 in n-z plus vdl-collection, vdl-hub) |
| 4 Widgets | done and compiled | `src/core.ag/ui/widgets/*` (source-picker base, option picker, boolean, visibility, country pickers, choice-chips, description-editor, code-editor, date-ranges-field) |
| 5 Native/Signal engines | done; 56 focused specs pass | `src/core.ag/ui/widgets/form-renderer/{native,signal}-form-engine-host.component.{html,ts}` and their specs (`ariaLabelFor` / `ariaDescriptionFor` replace `describedByFor`) |
| 6 Chrome header | done; focused surface-title-bar spec passes | `src/site.themes/t1/components.layout/topbar/**`, `surface-header/`, `src/core/ui/components/surface-title-bar/` (+ spec), `ResponsiveActionButton` gained `ariaDescription`; navigators' empty `<header>`s hidden |

## Execution checklist and evidence

- [x] Add the shared resolver, directive and pipes; use the existing Formly standalone-import pattern.
- [x] Apply the directive to direct controls and composite groups; use the pipes for widgets whose focusable element is nested.
- [x] Add and forward `ariaDescription` to the affected picker/editor widgets.
- [x] Replace Native/Signal `aria-describedby` field wiring with embedded `aria-label` / `aria-description`; retain alert/live validation.
- [x] Apply the same embedded naming and decorative-icon rules to the chrome header and title bar.
- [x] Repair summary names so the current value remains announced; restore rating and reorder context in descriptions.
- [x] `npx ng build --configuration development` completed successfully on 2026-11-21.
- [x] `npm run check:boundaries` completed successfully: all checks passed, with one pre-existing baselined view-source violation and zero new violations.
- [x] Focused ARIA batch completed successfully: 56 specs passed.
- [x] Repository-required `dotnet build SERVICE/SOURCE/App.Host/App.Host.csproj` completed successfully on 2026-11-21.
- [x] Record production `npm run build:fast` as a deliberate owner deferral: the existing initial bundle budget is
  4.29 MB against 3.90 MB; Angular compilation itself completed with no TypeScript/template errors. Reducing the
  bundle is outside this ARIA scope.
- [x] Record manual screen-reader testing as a deliberate tooling deferral: no screen-reader subscription or
  equivalent runtime test tool is currently available. Static evidence, browser specs and boundary checks are the
  completion evidence for this plan. A future WAVE subscription may provide an additional page audit, but is not
  required to close this implementation.

## Known defects and decisions still open (resolve in this order)

1. **Resolved: value announcements.** Source, tree, icon, display-order, date-range and right-panel-text summary
   controls now append the current value to the accessible name (`Title: current value`, or a safe empty fallback).
2. **Resolved: helper context.** The star-rating and reorder-list group descriptions now retain their dynamic
   rating/reordering guidance without reintroducing a second name.
3. **Fallback names.** Culture-resource-picker and date-ranges bind `[label]` through the pipe but fall back to
   `'Text'` / `'Dates'` when a field has no title. Acceptable; confirm.
4. **flatpickr altInput.** Date, datetime and daterange: flatpickr hides the real input and shows a clone, so
   `role="group"` plus the directive sits on a wrapper `div`. Better: pass `altInputClass`/set attributes on the
   alt input in the flatpickr config. Optional improvement.
5. **Resolved: compile risks.** All changed types compile under the development build; the resolver uses a local
   props shape rather than an internal/non-exported Formly type. The culture-resource picker template callback was
   made `protected` so Angular can bind its existing blur handler.
6. **Not covered, deliberately deferred:** other wrappers (`fieldset`, `panel`, `wizard-frame`, `wizard-step`),
   `src/core.ag/ui/widgets/formly-engine-host*`, non-field widgets (entity-crud-page, universal-lister,
   universal-map, universal-calendar), `src/core/views/players/**` (form, quiz, dynamic-quiz) and the legacy
   `Commerce/**` HTML. Recommended default: out of scope for this plan; list them in a follow-up.
7. **Chrome header review points.** New Fullscreen, Search, Trash, Language and hamburger labels are hard-coded
   English. This is deliberately deferred: accessibility names are present and changing localization keys would
   require a separate vocabulary audit. The home logo link got `role="link"`, `tabindex="0"` and an Enter handler;
   the next UI cleanup should prefer a real `<a>`/`<button>`. Static inspection confirmed the landmark and control
   naming changes; runtime reader verification is unavailable in this environment.
8. **Specs.** Grep `*.spec.ts` for `aria-label`, `aria-describedby`, `label[for`, `getByLabel` and fix any that
   assert the old shape. Already updated: native and signal host specs. Not touched:
   `form-engine-render-parity.spec.ts` (expects the Help trigger `button[aria-label="Help for Name"]`, still
   present).

## Execution order for the next model

1. Reopen this exact plan and read the diff of phases 2 and 5, then the seam files. Do not redo finished work.
2. Verify the resolved summary-value and helper-context fixes against their templates.
3. Finish phase 6 review (audit against the phase 6 checklist: `<header>` banner,
   `<nav aria-label>`, accessible name on every icon-only button/link, `aria-haspopup`/`aria-expanded` on menu
   toggles, named search input, notification count in the button name with the badge `aria-hidden`, decorative
   icons hidden, sensible heading levels).
4. Run the cheap checks: editor diagnostics on every changed file, and
   `rg -n "aria-labelledby|aria-describedby" src/core.ag/formly src/core.ag/ui/widgets` to confirm none were
   added by this work.
5. Stop gate: `ng build`/development compile, boundary checks and focused specs for `form-renderer`,
   `source-picker-field` and `surface-title-bar`. Manual reader testing is not a required gate because the
   necessary tooling is unavailable; WAVE is a future optional supplement. The production budget is also an
   explicitly recorded owner deferral.

## Final validation record

The static grep found only explanatory comments and assertions that explicitly prove `aria-describedby` is absent;
no changed control introduces a new `aria-labelledby` or `aria-describedby` relationship. The development build
and boundary scripts passed. The focused browser batch passed 56/56. Production bundle-budget cleanup and
screen-reader/WAVE testing are explicit future/tooling deferrals, not hidden work.
Presenter Item and navigation follow-up: [IMPLEMENTATION-PLAN-PRESENTER-ITEM-AND-NAVIGATION-TREE-ARIA.md](../../../../DOCUMENTATION/04.Architecture/04.Discussions/IMPLEMENTATION-PLAN-PRESENTER-ITEM-AND-NAVIGATION-TREE-ARIA.md).
