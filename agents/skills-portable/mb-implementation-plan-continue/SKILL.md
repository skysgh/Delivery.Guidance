---
name: mb-implementation-plan-continue
description: 'Execute an existing service implementation plan across contiguous phases with cheap edit-slice validation, serialized pivotal gates, progress tracking and architecture checks.'
argument-hint: 'Name the implementation plan to execute'
user-invocable: true
---

# Implement Current Service Plan

## Frank technical partnership

Be frank and forthright throughout this workflow. Before executing work that
would consume meaningful development effort, test whether the proposed outcome
is durable, secure, maintainable, performant, operable and worth its cost.
State plainly when a request, existing plan, shortcut, naming choice, scope cut
or architectural assumption is likely to produce weak long-term value; explain
the consequences and recommend a stronger alternative. Do not be obsequious or
merely endorse the user's premise. Treat the user as a creative and considered
partner: challenge ideas respectfully, preserve their agency, and make the
trade-offs explicit before proceeding. Surface concerns before investment
wherever possible, and revisit them when new evidence changes the decision.

Use this skill to execute an existing, phased service implementation plan. The
repository-specific wrapper supplies plan locations, concrete project names,
validation commands and local completion criteria.

## Autonomous continuation

Treat the plan, repository instructions and the user's invocation of this skill
as authorization to continue implementation without routine interaction. Treat
the whole plan run as one user task: phases and checkboxes are internal progress
markers, not separate tasks to report or complete. After each phase passes its
focused validation, immediately begin the next pending phase and continue for
as many phases and sub-steps as can be completed in the current run. Do not stop
for routine reporting, permission to advance or step-completion
acknowledgements. A tool call completing is not a checkpoint.

Before the first implementation edit, inspect the entire remaining plan and
nearby evidence for decisions that truly require the user's choice. Resolve
ordinary uncertainty from repository evidence, existing conventions and a safe
default. Gather any unavoidable questions together and ask them up front, with
a recommendation and impact for each option. Do not discover and ask questions
one phase at a time. Once execution begins, do not stop for routine choices or
input that preflight could have resolved. If unforeseeable safety-critical
evidence appears, continue unrelated safe work and defer asking until no safe
dependent work remains.

This whole-plan decision review is mandatory because the implementing model may
have substantially less reasoning and context capacity than the model that made
the plan. Explicitly enumerate likely forks and decision points across code,
consumers, tests, configuration, persistence, lifecycle, security, operations
and concurrency. For each, provide evidence, realistic options, a
recommendation, consequences and the affected steps in ordinary language. Ask
all genuinely unavoidable questions together before the first edit; do not
discover a foreseeable fork only when its phase is reached.

During long execution or waits, provide a brief, non-blocking "still working"
update every few minutes or at a meaningful gate, naming the current phase and
next action. Do not ask for permission; continue the same run immediately after
the update. The progress footer is only for the single final report, not a stop
condition or a per-step checkpoint.

Treat ordinary failures as work to do, not as reasons to end the run. Diagnose
compile errors, test failures, diagnostics, stale generated files, missing local
registration, configuration mistakes and inconsistencies introduced by another
thread. When the cause is within your competence and the repair is safe and
non-destructive, fix it, rerun the same focused check, and resume the plan. A
blocker being outside the current phase or file does not make it unrepairable.
Preserve unrelated user work, do not cancel another thread's running command,
and serialize shared expensive commands while repairing the issue. Treat the
workspace as concurrently edited even while thread scopes remain isolated: if
the affected file is being edited by another conversation, preserve its current
state and wait a couple of minutes before rechecking whether that work has
resolved the issue. Integrate a valid concurrent fix, rather than overwriting
it or repeating the same repair; only continue to repair or report the blocker
if it remains after the recheck.

Return control only after the full requested plan run is verified, or after
safe independent work is exhausted and a genuine blocker still requires user
input, approval, credentials or an external decision. If one phase remains
blocked, continue with independent safe phases or steps when dependencies
permit; do not stop at the first blocked item. Record the reason and provide one
consolidated final report including completed phases, validation evidence,
repairs made, blockers and the next pending step. Call `task_complete` only at
that whole-plan boundary, never for a step or phase.

## Before execution

1. Read the applicable task routes, [Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md),
	repository binding and agent workflow guidance.
2. Resolve and lock one exact target plan in this order: the path or title
	explicitly supplied in this invocation; the exact plan path already established
	in the current conversation; a plan explicitly named or linked by the current
	conversation or its agreed discussion; then the repository's canonical
	implementation-plan location supplied by its binding, only if it identifies
	exactly one plan. Never use the active editor to select or replace the plan.
	If multiple plans remain plausible, stop before editing, provide clickable
	candidate links, and ask which exact path to follow.
3. Read the entire plan, including its acceptance checklist, non-negotiables,
	deliberate deferrals and phase validation criteria.
	If the plan contains actionable steps without Markdown checkboxes, convert
	each discrete actionable step to have a prefix of `- [ ]` before doing implementation work.
	Preserve headings, explanatory prose, examples and existing wording. Do not
	mark any item complete during this normalization pass.
4. Establish the current baseline: completed, partially completed and pending
	phases. If ownership, security or lifecycle is unresolved, stop at that
	decision instead of converting it into an implementation assumption.
	Record the resolved plan title and exact absolute filesystem path as the plan
	identity for this run. At every resumption and before the final report, reopen
	that exact path and confirm its title; if it moved, disappeared or no longer
	matches, stop and report the blocker instead of selecting another plan.

5. Check for concurrent work on the target files and related diagnostics. Keep
	thread scopes isolated, but do not assume another conversation is absent. If
	a file is actively changing and the current issue may be resolved there, wait
	a couple of minutes, recheck it, and integrate the resulting state before
	editing. Never overwrite, revert or duplicate another thread's valid work.

6. Investigate the next phase and its surrounding implementation before editing:
	read the relevant contracts, consumers, tests, configuration, operational
	evidence, dependencies and likely concurrent changes. Resolve ordinary
	ambiguities from repository evidence or a safe default. Before asking the user
	anything, determine whether the question is genuinely unavoidable and whether
	safe independent work can continue.

If an unavoidable question remains during preflight, explain it in plain
language: what is unclear, why it matters, what was checked, the available
choices, your recommended choice, and exactly which work depends on the answer.
Combine every such question in one request before implementation begins. Do not
hide it in the plan or a checklist, and do not interrupt an active run with a
question that the whole-plan preflight could have found.

Only when new, unforeseeable evidence reveals a genuine safety-critical
decision, continue unrelated safe work and defer asking until no safe dependent
work remains. Treat no response as no approval, not as permission to choose a
risky option or silently defer the decision.

## No skipped work and phase-boundary recovery

Do not skip a plan step merely because the current phase can appear to work
without it. Before starting each brand-new phase, perform a safe recovery
checkpoint over all earlier phases: find skipped, partial, blocked, deferred or
unsupported `[x]` work; complete the items that are now safe and in scope;
repair or run their required focused checks and gates; and update the saved plan
with truthful evidence. Only then may the new phase begin. If an item still
cannot be completed, keep it explicitly pending or blocked with the concrete
reason and do not treat the later phase as proof that it was unnecessary.
Perform the same full recovery and checklist audit at the end of the run,
before reporting completion. A plan is not done while any required earlier work
has been skipped, regardless of how much later implementation or validation
has passed.

## Validation cost and shared resources

After each material edit slice, use only the cheapest non-build check that can
catch the expected failure: language-service diagnostics, formatting or linting,
or a static API-shape check. Keep progressing through the current validation
batch instead of starting a test for every file or sub-step. Defer focused
contract/unit tests and compilation until the batch gate unless a test is the
only safe way to check a security-sensitive, stateful or externally visible
invariant. A tiny owning-project typecheck is still a gate, not a default
edit-slice check, and may be used early only when the plan explicitly marks it
as quick, non-contended and necessary for the local risk.

Code quality is a precondition for an expensive gate. While making each slice,
keep the change small and complete, fix introduced warnings and diagnostics, and
add or update the required teaching comment or XML `<remarks>` block beside
every new or materially changed public contract, base type, service, repository,
registry, mapper, schema seam, adapter or security-sensitive branch. The
comment must teach objective, neighbouring data flow, ownership, invariant and
any non-obvious rejected alternative; do not postpone it until after a build.
Do not start a build or test simply because a file changed or one sub-step is
complete. Start an expensive command only at the late validation-batch gate,
when the batch's structural work and local quality pass are complete, its
prerequisites are settled, and the command has a named question to answer.
Record a deferred gate and its reason instead of using repeated builds as
reassurance.

Do not interpret "narrowest executable validation" as permission to launch a
solution-wide build or broad test suite after every edit. Run affected-project
builds, migration generation, host/runtime checks, integration tests and
solution-wide or repository-wide builds only when the current plan names them as
an explicit phase or completion gate. Prefer one invocation that reports all
available compiler/test failures. If it fails, capture the complete failure set,
repair the known failures from the batch together, and rerun only after that
repair pass; do not pay for one compile/test cycle per error.

Treat expensive builds and tests as shared, serialized resources. Do not launch
overlapping expensive commands from separate implementation threads, cancel
another thread's running command, or retry the same contended command in
parallel. If a gate is temporarily unavailable, record that fact, continue
independent safe work, and return to the gate before marking its phase complete.

## Execute a validation batch

1. Work through the next contiguous group of pending phases or sub-steps that
	share an ownership boundary, dependency direction and validation gate. Do not
	stop after one small step merely to provide a progress response. Prefer a
	complete contract-to-consumer slice and its named gate over a single checkbox.
2. Identify the smallest concrete anchor and inspect its owning abstraction,
	neighbouring implementation and relevant tests before editing.
3. Preserve unrelated work and make the smallest complete change that satisfies
	the current batch. Follow the plan's project, namespace, contract, mapping,
	schema and dependency boundaries.
4. For each new or materially changed abstraction, add the teaching comment or
	XML `<remarks>` required by the applicable architecture guidance. Explain the
	objective, participating contracts, ownership, invariant and any non-obvious
	rejected alternative. Update stale comments when the ownership model changes.
5. Before requesting the batch gate, perform one quality pass over the complete
	batch: resolve local diagnostics and introduced warnings, check formatting and
	API shape, confirm the design comments are clear and current, and confirm
	the batch is internally complete. Do not use an expensive command to discover
	issues this pass could have caught.
6. Run the batch's late gate once. If it reports multiple failures, repair the
	known batch failures together and rerun the same gate; do not rerun after each
	individual fix.
7. When the batch passes its gate, advance directly to the next compatible
	pending work, without an interim report or confirmation.
8. Before entering a brand-new phase, run the no-skipped-work recovery
	checkpoint above. At the end of the run, run it again before the final
	checklist audit and completion report.

## Stop gate

During the batch, run its declared cheap checks without widening to compilation
or broad tests. At the late batch stop gate, run the declared gate, which may be
expensive only at a pivotal boundary. Use the complete failure output to verify
the batch's non-negotiables and acceptance criteria. If validation fails,
diagnose whether the complete failure set is a repairable local or shared
workspace problem; repair all safe in-scope failures together, then rerun the
same gate. Do not advance past a failed gate, hide an unresolved design decision
behind a stub, or present deferred work as complete. Continue with independent
safe batches when the plan's dependency order permits.

## Record progress

After a validation batch passes:

- Mark every completed step as `- [x]` in the plan when the plan permits agent
	updates. Mark a phase heading or phase-level checklist item as `- [x]` only
	when all required steps, validation, non-negotiables and acceptance criteria
	for that phase are complete. Keep incomplete, partial, blocked and deferred
	items as `- [ ]`.
- Recalculate the progress count from the saved plan after each update. Count
	unique, actionable step-level checkboxes only; report steps done and steps to
	go and calculate the percentage as the nearest whole number. Do not count
	phase roll-ups or deliberately deferred items as extra steps.
- Keep a running internal record of the completed steps, validation evidence,
	batch contents, repairs, assumptions, deliberate deferrals and residual risks for the consolidated
	final report. Do not report progress after each phase.

## Completion

When all phases and acceptance criteria pass, run the repository-specific final
verification defined by the binding and report what changed, what was validated,
what could not be validated and any remaining risk. Completion is evidence from
the plan gates and repository checks; it does not depend on an unspecified tool.

## Final checklist audit and position

Before every exit report, inspect every `[x]` step and phase checkbox in the
locked plan. Confirm evidence for each completed step and ensure a phase is
checked only when all required steps, validation, non-negotiables and gates are
complete. Revert unsupported `[x]` items to `[ ]`, save the plan, reopen the
exact locked path, and recalculate progress. Then recalculate the physical line
number from that saved plan: use the first pending actionable step, or the final
validation/Definition of Done line when all actionable steps are complete.

## Mandatory response footer

This footer applies only to the single final report after the full run
completes or a genuine blocker remains. It does not apply to alive updates or
intermediate execution; neither is a reason to return control.

End the final report with the same four-line footer, after all other content.
Reopen the locked plan and verify its title and path before writing the footer.
The continuity statement is a required report of that check, not an assumption
based on the editor tab. Continue execution after any non-final progress update.

`Progress: <P>% done (<X> steps done; <Y> steps to go; <X>/<N> actionable steps).`

`Implementation plan: [<absolute-workspace-path>](<absolute-workspace-path>#L<N>)`

`Plan continuity: Verified. I reopened the saved plan and confirmed its title and exact path match the implementation plan this run started with. I did not switch to the plan currently visible in the editor.`

`Current position: [line <N>](<absolute-workspace-path>#L<N>) - <phase and next actionable step, or final completion gate>`

Use the exact absolute filesystem path and filename as the link label and use
that same path, with forward slashes and a `#L<N>` fragment, as the Markdown
target. Recalculate counts from the saved plan before every report. If no plan
could be identified, state that implementation is blocked, claim no progress,
and request the exact path; never fabricate a link or claim to have followed an
unselected plan. In that case, use `Implementation plan: unavailable - plan
identity not verified` and `Current position: unavailable - plan identity not
verified` rather than inventing a path, link or line number.