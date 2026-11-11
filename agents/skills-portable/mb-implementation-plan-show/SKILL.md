---
name: mb-implementation-plan-show
description: "Show and update the current discussion and implementation plan, reconcile its [x]/[ ] progress from recorded evidence without starting expensive validation, and report the line that represents the next work."
argument-hint: "[implementation plan or discussion document]"
user-invocable: true
---

# Show Current Implementation Plan

## Frank technical partnership

Be frank and forthright throughout this workflow. Before reconciling or
endorsing work that would drive meaningful development effort, test whether the
proposed outcome is durable, secure, maintainable, performant, operable and
worth its cost. State plainly when a request, shortcut, naming choice, scope
cut or architectural assumption is likely to produce weak long-term value;
explain the consequences and recommend a stronger alternative. Do not be
obsequious or merely endorse the user's premise. Treat the user as a creative
and considered partner: challenge ideas respectfully, preserve their agency,
and make the trade-offs explicit before proceeding. Surface concerns before
investment wherever possible, and revisit them when new evidence changes the
decision.

Use this skill when the user asks for the current discussion, implementation
plan, progress, checklist state or next plan line. This is a mutating workflow:
the implementation-plan document itself must be updated. The chat response is
only a report of the saved result. The repository-specific wrapper supplies
canonical document locations, filename patterns and validation commands.

## Resolve the documents

1. Identify the current discussion document, if one exists. Prefer, in order:
   an explicit path or title in the current conversation, the document open in
   the active editor, and a document explicitly linked by the current work.
   Do not invent a discussion document from a similar filename. If none can be
   identified, report `Current discussion: none identified.`
2. Identify and lock the implementation plan. Prefer an explicit path or title
   in this invocation, then the exact plan path already established in the
   current conversation, then a plan explicitly named or linked by the current
   discussion or conversation, then the repository's canonical location and
   filename pattern supplied by its binding when that identifies exactly one
   plan. The active editor is not a plan-selection fallback. If more than one
   plan remains plausible, stop and name the clickable choices instead of
   silently selecting one. Do not change a locked path unless the user explicitly
   requests a different plan.
3. Read the complete discussion and plan before reporting progress. Follow
   links from the discussion when they identify the plan, but treat the plan
   itself as the authority for phase order, acceptance criteria and stop gates.

Before doing completion analysis or any other plan work, normalize the plan's
actionable structure. Every discrete phase and step must have an explicit
checkbox. Preserve the original wording and order. Keep phase headings as
headings, and add a phase-level `- [ ]` item immediately below a heading when
the phase itself has no checkbox. Add `- [ ]` to unmarked actionable steps.
Save this normalization and verify it before reconciling any `[x]` state.

## Validation evidence policy

This skill reconciles recorded evidence; it must not start a build, test suite
or runtime check merely to fill a missing checkbox. Treat a cheap focused check
as evidence only for the local edit or contract it covers. Treat affected-
project builds, migration generation, host/runtime checks, integration tests and
solution-wide or repository-wide builds as evidence only when the plan's named
phase or completion gate requires them. If that gate has not run, leave the
item unchecked and report the missing gate as the next action. Do not trigger
overlapping expensive validation while another implementation thread may be
using the shared build resources.

Plans should prefer late validation-batch gates over midpoint compilation and
testing. A saved plan may group compatible backend or frontend steps and defer
the gate until contracts, implementations, mappings, registrations, comments and
configuration in that group are complete. When recorded gate output contains
multiple failures, reconcile the batch only after the failure set has been
collected and the corresponding consolidated repair pass is evidenced; do not
require separate compile/test evidence for every individual repair.

Do not use this workflow to compensate for missing implementation discipline.
Reconcile recorded evidence that the changed batch is carefully implemented,
that required teaching comments or XML `<remarks>` blocks are present and
current, and that cheap diagnostics, formatting, static checks or focused tests
are clean. Do not start an expensive build just to make the plan look complete;
leave the gate unchecked, record why it is still needed, and defer it until the
phase is otherwise ready and the gate answers a specific unresolved question.

When this report is used during an implementation run, do not treat the first
pending or blocked item as a reason to stop. Distinguish a genuine decision,
approval, credential, external-input or unrepaired ownership blocker from an
ordinary failure that the implementing agent can safely fix. Record repairable
failures as work to resolve and keep the execution workflow moving through
independent pending phases when the plan's dependency order permits. This show
workflow itself only reconciles recorded evidence; it must not launch validation
or claim that a repair was made without evidence.

## Reconcile checklist state

Review every actionable plan item and preserve its existing wording and order.
Use `- [x]` only when the item is achieved and there is evidence in the current
conversation, implementation, focused validation, runtime evidence or recorded
decision that satisfies the item's acceptance condition. Use `- [ ]` when the
item is pending, partial, blocked, deferred or lacks that evidence.

Mark completed steps `[x]`. Mark a phase-level item `[x]` only when every step,
verification, non-negotiable and stop gate belonging to that phase is complete
and supported by evidence. A phase remains `[ ]` while any required work under
it is open, even if some steps are complete.

- A design agreement alone does not prove implementation or validation.
- A phase is not complete while one of its required actions, verification steps,
  non-negotiables or stop gates remains open.
- Do not mark future work complete because a later phase is described as if it
  already exists.
- If an existing `[x]` is not supported by evidence, change it to `[ ]` and
  report that correction. Do not erase the surrounding explanation.
- The normalization step above must happen before this reconciliation so the
   plan has an unambiguous `[x]` or `[ ]` state for every phase and step. Leave
   prose, examples and headings unmodified.

## No skipped work

This workflow must not make a plan look complete by overlooking skipped work.
During reconciliation, inspect every earlier phase for actionable steps that
were skipped, partially done, deferred without an explicit decision, blocked
without a current reason, or marked `[x]` without evidence. Return those items
to `[ ]` or an explicit blocked/deferred state and report the reason. At safe
phase boundaries, the implementing workflow must first return to and complete
earlier recoverable work before starting a brand-new phase; this show workflow
must expose any such recovery work rather than treating later progress as
substitution. Immediately before reporting, repeat the audit across the whole
plan, including the final validation and Definition of Done, and do not report
the plan as complete while any required skipped work remains.

Write the reconciled checklist back to the implementation-plan document before
producing the report. This write-back is mandatory; do not place the `[x]` and
`[ ]` checklist only in the chat response. Preserve unrelated user changes and
do not rewrite completed history merely to change style. If the document is
read-only, cannot be safely edited, or the update would require an unresolved
design decision, stop and report that the plan was not updated. Do not provide
a chat-only replacement checklist as though it were the saved plan.

After saving, reopen or reread the plan and verify that the expected checklist
changes are present. Confirm that its saved title and exact path match the plan
locked during resolution; do not switch to a document currently visible in the
editor. Only then calculate the representative line number and progress, and
report the saved plan.

Immediately before reporting, audit every `[x]` step and phase checkbox in the
saved plan. Confirm evidence for each completed step and confirm every completed
phase has all required steps, validation, non-negotiables and gates satisfied.
Change unsupported `[x]` items back to `[ ]`, save, reopen the locked plan, and
recalculate progress and the representative line number. The line number must
refer to the final saved document after this audit.

## Calculate progress

Calculate step progress from step-level checklist items only. Do not count
phase-level roll-up items as steps, because doing so would count the same work
twice. Report the percentage as completed steps divided by total steps, rounded
to the nearest whole number, in this form:

`Progress: N% done (X steps done; Y steps to go; X/T actionable steps).`

Count only actionable step-level checkboxes. Do not count phase-level roll-ups
or deliberately deferred items as extra steps. If the plan has no actionable
steps, report `Progress: 0% done (0 steps done; 0 steps to go; 0/0 actionable
steps).` Also report completed and remaining phases when phase-level items exist.

## Choose the representative line

After any checklist edits, recalculate line numbers from the saved plan. Report
one line number that best represents the current position:

1. Use the first remaining `- [ ]` item in the earliest incomplete phase.
2. If that item is only a supporting note, use the governing phase heading or
   the next executable step instead.
3. If every actionable item is checked, use the final validation or Definition
   of Done line and state that the plan appears complete.

The line number must refer to the implementation-plan file after reconciliation,
not to a copied excerpt or an earlier version. Include the phase or item text so
the number can be checked quickly.

## Report format

Report in this order:

1. A clickable Markdown link to the current discussion document, when one was
   identified. If there is none, use the explicit no-discussion statement above.
2. The implementation-plan title and a clickable Markdown link to the plan.
3. A concise reconciliation summary and a short evidence note listing checks
   supporting completed items and the first blocker, missing evidence or next action.
4. `Progress: N% done (X steps done; Y steps to go; X/T actionable steps).` Include completed and
   remaining phase counts when phase-level items exist.
   The complete `[x]` and `[ ]` checklist belongs in the linked implementation
   plan document; do not duplicate it in chat unless the user explicitly asks
   for the full checklist as well.

Use labelled Markdown links with absolute filesystem paths for local files.
Never present a local document path as plain text or only inside backticks. The
implementation-plan link must use the complete resolved absolute path as its
label and use that same path, with forward slashes and a `#L<N>` fragment, as
its target rather than a shortened filename or ambiguous label. The line
fragment must point to the first pending actionable step or final completion
gate. Distinguish verified evidence from assumptions, and say explicitly when
the plan could not be written back or when no discussion document was found.

## Required continuity footer

Every response must end with this four-line footer, after all other report
content. Reopen or reread the locked plan before reporting and verify its title
and exact saved path. This explicit check must confirm that the plan is still
the one selected at the start of this workflow, not merely the plan currently
visible in the editor. The final line number must be recalculated after the
checkbox audit and point to the first pending step, or the final completion gate
when all actionable steps are complete.

`Progress: <P>% done (<X> steps done; <Y> steps to go; <X>/<T> actionable steps).`

`Implementation plan: [<absolute-workspace-path>](<absolute-workspace-path>#L<N>)`

`Plan continuity: Verified. I reopened the saved plan and confirmed its title and exact path match the plan this workflow started with. I did not switch to the plan currently visible in the editor.`

`Current position: [line <N>](<absolute-workspace-path>#L<N>) - <phase and next actionable step, or final completion gate>`

Replace placeholders with values calculated from the saved plan. If the plan is
ambiguous or cannot be verified, do not update or report a different plan as
though it were followed; state that execution is blocked and ask for its exact
path. When naming candidates, use absolute-path clickable links and say none was
followed. If no plan can be resolved or reopened, use `Implementation plan:
unavailable - plan identity not verified` and `Current position: unavailable -
plan identity not verified`; do not invent a path, link or line number.

---

## Example Trigger Prompts

- `/mb-implementation-plan-show`
- `Show the current discussion and tell me the next line in the implementation plan.`
- `Reconcile the implementation plan checkboxes and report where we are.`