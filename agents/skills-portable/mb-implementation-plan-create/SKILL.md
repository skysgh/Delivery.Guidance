---
name: mb-implementation-plan-create
description: 'Turn a service design or refactoring discussion into a phased, executable implementation plan that supports parallel progress with cheap edit-slice checks and pivotal validation gates.'
argument-hint: 'Describe the capability, cleanup or architecture change to plan'
user-invocable: true
---

# Create Service Implementation Plan

## Frank technical partnership

Be frank and forthright throughout this workflow. Before planning work that
would consume meaningful development effort, test whether the proposed outcome
is durable, secure, maintainable, performant, operable and worth its cost.
State plainly when a request, shortcut, naming choice, scope cut or
architectural assumption is likely to produce weak long-term value; explain the
consequences and recommend a stronger alternative. Do not be obsequious or
merely endorse the user's premise. Treat the user as a creative and considered
partner: challenge ideas respectfully, preserve their agency, and make the
trade-offs explicit before proceeding. Surface concerns before investment
wherever possible, and revisit them when new evidence changes the decision.

## Code quality before expensive validation

Plans are instructions for both human developers and agents. Require careful,
small, complete implementation slices rather than a burst of speculative edits.
For every new or materially changed contract, base type, application service,
repository, registry, mapper, schema seam, adapter or security-sensitive branch,
require a useful teaching comment or XML `<remarks>` block at the design point.
It must explain the objective, neighbouring contract/data flow, ownership, the
invariant and any non-obvious rejected alternative; it must not be empty
narration. Update stale comments in the same slice. Do this while the code is
being written, not as cleanup after a build.

Each edit slice must first pass a quality check that is cheap enough to repeat:
inspect language-service diagnostics, formatting or lint results and focused
static shape checks. Defer focused unit or contract tests until the validation
batch gate unless the test is the only safe way to check a security-sensitive,
stateful or externally visible invariant. Fix obvious defects and warnings
introduced by the batch before starting its gate. A build is not a substitute
for this care, and a changed file is not by itself a reason to start one.

Treat compilation, migration generation, host/runtime checks, integration tests
and solution-wide tests as expensive shared resources. Defer them until a named
pivotal gate when they are absolutely necessary to answer a specific question or
unlock the next phase. The plan must record the gate, its evidence, prerequisites
and reason for any deferral; it must not repeat an expensive command merely to
gain reassurance.

## Batch-first validation and prompt efficiency

Do not make every small edit, phase paragraph or individual file a compilation
or test boundary. Group compatible implementation steps into a validation
batch with one ownership boundary and one clear completion question. During the
batch, use editor/language-service diagnostics, formatting, static shape checks
and local reasoning without starting a build or broad test run. Keep the batch
internally coherent: contracts and implementations, a backend slice and its
mapping, or a frontend capability and its registered wiring should normally be
completed together.

Place compilation, migrations, host checks and tests as late as safely possible:
after the batch's structural edits, teaching comments, registrations and
configuration are complete, and before the next dependent boundary is declared
complete. Prefer one gate that can report many failures over several midpoint
gates that each discover only one missing using, XML comment, registration or
type. A late gate is not permission to accumulate unrelated work or hide a
security, ownership or destructive-action decision; split the batch when the
boundary or risk changes.

When a late gate fails, collect the complete failure set from that invocation,
classify all failures introduced by the batch, and repair them in one
consolidated pass where safe. Do not rerun compilation or tests after each
individual repair. Rerun the same gate only after the known batch failures have
been addressed, or earlier when a failure reveals that the batch assumption is
unsafe. Plans must state the batch contents, late gate, evidence it collects and
repair/retry rule for both service and client work.

Use the [Holistic Development Architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md)
as the source of architectural order. The repository-specific wrapper supplies
local plan destinations, project names, commands and implementation bindings.

## Read first

1. Read the applicable task routes, holistic architecture, documentation
	conventions and repository or platform binding.
2. Review the available conversation, design notes and existing implementation
	evidence. Do not treat an unresolved ownership, security or lifecycle question
	as an implementation detail.

## Build the plan

Capture the problem, root cause, chosen approach, rejected alternatives, scope,
owning LDM and domain, affected boundaries, dependencies, security and data rules,
persistence or external effects, mappings, startup participation, tests, failure
handling, deliberate deferrals and operational evidence.

Structure the work as sequential phases from contracts and structural seams through
implementation, batched validation and broader validation. Each phase must state:

- the exact repository paths or binding-defined locations;
- concrete, bite-sized actions and any required contract or vocabulary changes;
- cheap in-batch checks, the validation-batch contents and the late tests,
  builds or runtime checks that form its gate;
- explicit non-negotiables and a stop gate; and
- the evidence required before the next phase may begin.

Make the plan executable by another developer or agent without inventing missing
ownership, dependency direction, schema, mapping or security policy. Include code
shapes or examples when they remove meaningful ambiguity, but do not prescribe
local type names that the repository binding has not established.

Every plan must state the owning boundary, contract constellation, dependency
direction, security and data rules, persistence or external effects, mappings,
startup participation, tests, failure handling, deliberate deferrals and stop gates.

Before declaring the plan ready, investigate the repository, applicable guidance,
existing plans, current implementation evidence, consumers, tests, configuration,
operational constraints and likely cross-thread changes deeply enough to expose
decisions that would otherwise interrupt implementation. Resolve ordinary
questions through evidence and a safe default where possible. Do not defer
investigation merely because implementation has not started. Treat plan creation
as the implementation preflight: collect every unavoidable user decision into
one early, consolidated question set before execution begins; do not ask
discoverable questions one phase at a time later.

If a question genuinely cannot be resolved safely, surface it before presenting
the plan as ready. Explain in plain language what is unclear, why it matters,
what evidence was checked, the realistic options and your recommended default.
State exactly what work is blocked, what can proceed safely, and what answer is
needed. Do not use cryptic shorthand, vague "please clarify" prompts or discover
high-stakes ownership, security, lifecycle or destructive-action questions
halfway through execution when reasonable upfront analysis could have exposed
them. Gather the questions in one request before implementation starts.

The unresolved questions and their explanations must be surfaced directly in
the chat before the plan is presented or buried in a saved plan for the user to
find. For each question, explain it for a non-specialist: describe the concrete
choice in ordinary words, list the realistic options, recommend one, explain why,
and say what changes depending on the answer. Ask all such questions together
before saving a plan that depends on their answers. Do not treat silence, the
user's failure to open the plan, or an unchecked plan note as consent. Once
execution begins, do not stop for routine choices or questions the preflight
could resolve.

This is a MUST condition because the implementing model may have substantially
less reasoning and context capacity than the model creating the plan. Before
the plan is ready, investigate likely forks across code, consumers, tests,
configuration, persistence, lifecycle, security, operations and concurrent
work. For every fork, document the concrete choice, evidence, realistic
options, recommendation, consequences and affected work in ordinary language.
Ask the user all genuinely unavoidable questions together before saving a plan;
record safe defaults when no question remains. Do not leave a foreseeable
decision for a later phase.

## Organise for parallel progress

Plan the work so independent implementation threads can proceed without waiting
for a full compilation after every edit. Every implementation phase and material
edit slice must name a cheap, focused check that can catch its likely contract,
type, formatting or local behaviour error. Examples include language-service
diagnostics, a formatter or linter, a focused contract test, a narrow unit test,
or a static API-shape check. Compilation is not an edit-slice default; use a
tiny owning-project typecheck between gates only when the plan explicitly marks
it as quick, non-contended and necessary for the local risk.

Parallel threads are isolated by ownership and scope, not by pretending the
workspace is isolated. Assume another conversation, developer or agent may be
editing the same files or running a related check. Before changing a file that
has concurrent work, preserve and inspect the current state, then wait a couple
of minutes and recheck the file or diagnostic when the issue may be resolved by
that work. Integrate the resulting state instead of overwriting it. Do not
duplicate a repair, revert another thread's valid change, or claim a blocker
until the recheck shows it remains.

Treat compilation and broad test execution as scheduled resources, not as a
default reaction to every file change. Mark affected-project builds, migration
generation, host/runtime checks, integration tests and solution-wide or
repository-wide builds as **expensive gates**. Place them only at pivotal phase
boundaries where their evidence is needed, and include the exact gate, its
owner, its prerequisites and the phase it unlocks. Do not require the same
expensive command in several consecutive phases unless the plan explains the
changed risk that justifies repeating it.

Keep phases independently executable between expensive gates. A blocked or
deferred gate must be recorded with its reason and must not prevent unrelated
safe phases from progressing. Do not start overlapping expensive builds or
tests from separate threads; serialize those gates through the repository's
normal task/process mechanism and preserve another thread's running work.
Cheap focused validation remains mandatory after each edit slice, even when the
next expensive gate is deliberately deferred.

Before scheduling an expensive gate, require a local quality pass: the changed
code is internally consistent, design comments are present and current, focused
diagnostics/checks are clean, and the gate has a concrete question to answer.
This keeps build time for evidence that cannot be obtained more cheaply.

## Require persistent execution

Every executable plan must explicitly instruct its implementing agent to move
directly from each passing phase or step to the next pending phase or step and
to continue for as many phases and sub-steps as the current run can complete.
Treat the whole plan as one user task; checkboxes and phases are internal
progress markers, not separate tasks to report or complete. Do not stop for
routine status reporting, permission to advance, or step-completion
acknowledgements. Before the first edit, review the entire remaining plan for
user decisions and ask all genuinely necessary questions together. Once
execution starts, resolve ordinary uncertainty from evidence and safe defaults.
If new safety-critical evidence appears, continue unrelated safe work and ask
only when no safe dependent work remains.

During long execution or waits, require brief, non-blocking "still working"
updates every few minutes or at meaningful gates, naming the current phase and
next action. These updates are not checkpoints or completion signals: continue
the same run immediately without requesting permission.

The plan must say that ordinary compile errors, test failures, diagnostics,
stale generated files, missing local registration, configuration mistakes and
cross-thread inconsistencies are repair work when the agent can fix them safely
and within its competence. The agent must repair the cause, rerun the same
focused check and resume rather than stopping for routine status or permission.
The plan must also require preservation of unrelated work, no cancellation of
another thread's running command and serialized use of shared expensive gates.

Only an unresolved ownership or lifecycle decision, required approval for a
destructive or security-sensitive action, unavailable credentials or external
input, or a blocker that remains after reasonable in-scope repair attempts may
stop execution. Require the agent to continue independent safe work when plan
dependencies permit and to record repairs and genuine blockers in its final
report. Do not call `task_complete` or return control between steps or phases;
do so only once the full requested plan run is verified or a genuine blocker
remains after safe work is exhausted.

## Never skip planned work

Do not design the plan or its execution instructions around silently skipping
steps. Every actionable step must either be completed with evidence, remain
explicitly pending or blocked with a recorded reason, or be deliberately
deferred as a named decision; "not needed anymore" is not a valid implicit
completion state. Before a brand-new phase starts, schedule a safe continuity
checkpoint: review earlier phases for skipped, partial, blocked or unsupported
completed items, complete any work that can now be safely completed, and
reconcile the saved checkboxes and evidence before advancing. Repeat this
checkpoint at the end of the run and do not present the plan as complete while
any earlier skipped work, required gate, non-negotiable or acceptance criterion
remains unresolved.

## Track execution progress

Before doing implementation work, inspect the saved plan. If its phases or
actionable steps do not use Markdown task checkboxes, add unchecked `[ ]`
checkboxes first. Keep the plan's checklist current while work proceeds:

- mark a completed phase or step `[x]` as soon as its acceptance evidence is
	available;
- leave incomplete, blocked or deferred work as `[ ]` and state the reason next
	to it; and
- calculate completion as completed actionable checkboxes divided by total
	actionable checkboxes. Do not count headings, notes or deliberately deferred
	items as completed work.

Every discrete implementation step in the saved plan must have a checkbox.
Count step-level actionable checkboxes only; do not count phase roll-ups or
deliberately deferred items in addition to their executable steps. Initialize
each checkbox from verified existing evidence, leaving unsupported work
unchecked. Calculate the percentage as completed steps divided by total steps,
rounded to the nearest whole number. If there are no actionable steps, report
`0% done (0 steps done; 0 steps to go; 0/0 actionable steps)`.

## Save and review

Write the plan to the canonical destination supplied by the repository binding,
using the repository's standard filename and navigation links. Review the complete
document for broken local links, contradictory phases, missing acceptance evidence,
unsafe defaults and deferred decisions disguised as completed work. Present the
saved plan with a clickable link and a concise summary of its scope and gates.
After saving, reopen the exact saved path and verify its title, checklist and
resolved location. That saved document becomes this workflow's locked plan
identity. Never substitute a different plan because it is open in the editor.

## Mandatory response footer

Immediately before each report, audit every `[x]` step and phase checkbox in the
saved plan. Confirm evidence for each completed step and confirm every completed
phase has all required steps, validation, non-negotiables and gates satisfied.
Change unsupported `[x]` items back to `[ ]`, save, reopen the exact plan and
recalculate progress and line numbers. Use the earliest pending actionable step
as the current position; if none remain, use the final validation or Definition
of Done line. The line number must come from the saved plan after this audit.

For a plan-only request, end the single final response with these four lines,
recalculated from the audited saved plan and verified saved path. For a
plan-and-implementation request, do not report or emit this footer after saving
the plan; continue execution and include the audited footer only in the final
response after the whole plan run:

`Progress: <P>% done (<X> steps done; <Y> steps to go; <X>/<N> actionable steps).`

`Implementation plan: [<absolute-workspace-path>](<absolute-workspace-path>#L<N>)`

`Plan continuity: Verified. I rechecked the saved plan title and path; this workflow is still using the plan it created and established. I did not substitute the plan currently visible in the editor.`

`Current position: [line <N>](<absolute-workspace-path>#L<N>) - <phase and next actionable step, or final completion gate>`

For a newly created plan, count verified already-completed steps only when the
plan records evidence for them; otherwise they remain steps to go. If no plan
could be saved or its identity cannot be verified, stop and report that no plan
was followed rather than linking to a different document. If the plan cannot be
resolved or reopened, use `Implementation plan: unavailable - plan identity not verified`
and `Current position: unavailable - plan identity not verified`; do not invent a
path, link or line number.

The plan link must use the absolute filesystem path, with forward slashes in the
Markdown target so VS Code can open it. Include the `#L<N>` line fragment for the
current position when reporting it; the separate linked current-position line
must identify the first pending actionable step or final completion gate.

If the user asked only to create a plan, save and report that deliverable once.
If the request also asks to implement the planned work, immediately continue
into the saved plan in the same run after saving it. Do not return control,
request another confirmation, or call `task_complete` between plan creation and
its requested execution. Progress updates during execution must not include the
final response footer.