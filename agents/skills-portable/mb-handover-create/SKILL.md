---
name: mb-handover-create
description: "Assess whether a conversation's context is burdening progress and, when warranted, create a self-contained handover that lets a less capable model continue the main implementation plan without losing bounded side work."
argument-hint: '[handover topic, discussion path, or implementation plan path]'
user-invocable: true
---

# Create MB Handover

Create a continuation document that transfers enough architectural context,
implementation evidence and executable next steps for another developer or agent
to continue safely. This is the reusable workflow. Repository wrappers should
supply project, documentation, validation and nested-repository bindings instead
of copying this procedure.

This workflow owns the Markdown composition as well as the handover contract.
Apply the fallback procedure below when a specialised document-writing helper
is unavailable; do not stop with a chat-only summary.

## When to use

Use this skill when a conversation may be too context-heavy to continue
reliably, or when a detailed continuation handover is explicitly requested.
Do not use it for a short status reply, a code review, release notes or a new
implementation plan.

## Context-transfer decision

Before creating a document, decide whether the conversation's context is both
materially large and interfering with progress or reliable continuation. Look
for evidence in the conversation, such as repeated recaps, growing difficulty
tracking decisions or open work, substantial parallel workstreams, or the user
reporting that progress has slowed. A long prompt, repository instructions or
technical subject matter alone do not prove that the conversation is slowing
progress.

State a clear **handover warranted** or **handover not warranted** verdict and
briefly name the evidence. Do not claim measured slowdown or context exhaustion
unless it was actually observed. If a handover is not warranted, do not create a
file; explain the verdict in the response. A direct, explicit request to create
a handover overrides this no-file outcome, but still record the assessment and
its limits in the document.

When a handover is warranted or explicitly requested, write for a new chat with
a less capable model: make it independently understandable, spell out terms
and decisions, use short numbered actions, and never rely on phrases such as
"as discussed" or "continue where we left off". Separate verified facts,
assumptions and unknowns. Do not reproduce the whole conversation.

## Inputs and discovery

1. Accept explicit discussion path(s), implementation-plan path, topic, output
   path and editor preference when supplied.
2. Otherwise resolve the primary implementation plan from the conversation
   and its explicitly linked project plan. Do not choose a plan merely because
   it is open in the editor. If no saved plan exists, say so and derive a
   clearly labelled working plan from the conversation; do not present it as an
   approved or saved plan.
3. Follow the plan's related-discussion links to find the authoritative current
   discussion paper. Do not guess between similarly named papers.
4. Resolve **previous discussion papers** from:
   - explicit prompt arguments;
   - links in the current discussion and implementation plan;
   - predecessor papers named in the implementation log or decision history.
   Include only papers that materially explain a current boundary or decision.
5. Read the current discussion, plan status/checklist/log/deferrals and the
   relevant predecessor papers. Do not copy whole documents into the handover.
6. Inspect every relevant Git boundary. Preserve dirty and untracked work; never
   reset, clean, checkout, commit or push as part of this skill.
7. Identify any side implementation plan or bounded task currently being
   finished alongside the primary plan. Record its exact scope, status, next
   action, completion gate and the explicit point at which work must return to
   the primary plan. If there is no side work, say so. Do not assume a side task
   is the new primary objective or silently abandon the main plan.

Before writing, establish these facts:

- date, branch and repository;
- evidence and verdict for the context-transfer decision;
- the primary plan's exact identity, status, next step and completion gate, or
  an explicit statement that no saved plan was found;
- side-plan scope, status and return trigger, or an explicit statement that
  there is no side plan;
- completed work supported by evidence;
- partial and open work;
- deliberate deferrals and unresolved decisions;
- changed files and owning boundaries;
- commands, runtime checks and known failures;
- the next smallest executable step and its stop gate.

## Handover document contract

Create the document at the repository-bound location supplied by the wrapper,
using its filename convention. Unless a wrapper says otherwise, use a stable
ASCII filename such as `HANDOVER-YYYY-MM-DD-<short-topic>.md`.

The handover must contain these sections, in this order or an equally clear
structure. State when a category does not apply instead of omitting it or
guessing:

1. **Context Assessment**: warranted/not warranted, observed evidence and
   limitations; record an explicit-request override if applicable.
2. **Start Here**: purpose, date, repository, stop-gate status and first actions.
3. **Authoritative References**: current discussion, saved plan and relevant
   predecessors, or an explicit statement that none were found.
4. **Primary Implementation Plan**: exact saved-plan identity and current
   position, ordered next actions and completion gate. If no saved plan exists,
   provide the clearly labelled conversation-derived working plan and do not
   imply it was approved or persisted elsewhere.
5. **Side Plans and Return to Main**: each side task's bounded scope, status,
   next action, validation/stop gate and exact return trigger for the primary
   plan; state "none" when there is no side work.
6. **Current Outcome and Acceptance Target**: the user-visible or operational
   result and its real completion gate.
7. **Architecture and Ownership**: LDM/domain/project boundaries, contracts,
   mappings, persistence, security, lifecycle and the alternatives rejected.
8. **Progress Ledger**: separate completed/evidenced, partial, open and deferred
   work. Never convert a plan description or compile result into runtime proof.
9. **Implementation Inventory**: concrete files, symbols, projects, assets,
   migrations, seeders, tests and nested-repository ownership.
10. **Exact Next Steps**: numbered steps with anchor, owner, smallest
    edit/investigation, focused validation and stop condition. Make ordering and
    dependencies explicit, including when to return from side work to the main
    plan.
11. **Validation and Operations**: real commands, runtime prerequisites, safe
    migration/startup procedures, browser routes and known infrastructure gaps.
12. **Do Not Do Next**: tempting actions that would violate ownership, security,
    persistence or replacement boundaries.
13. **Continuation Prompt**: a short copyable prompt naming the handover,
    primary plan, side-plan return trigger, references and next focused stop
    gate.

### Required ending inside the handover

The final section of the saved handover must contain a **Document Links** block
with clickable labelled links to:

- the handover document itself;
- the current implementation plan, if one exists; and
- every materially relevant current or previous discussion paper identified by
  the discovery step, if one exists.

Use workspace-relative Markdown links. Do not use `file://`, `vscode://`, raw
filesystem paths, or links to secrets. The self-link may use the handover's
workspace-relative path from its documentation location. If no saved plan or
discussion papers exist, say so in the block rather than inventing links.

## Final response and editor opening

After saving and validating the handover, the skill's final response must contain
clickable labelled links to the same available categories:

- **Handover**: the saved handover document;
- **Implementation plan**: the current plan, or state that no saved plan exists;
- **Discussion papers**: the current paper and relevant previous papers, or
  state that none were found.

If the environment exposes a VS Code command or editor-opening tool, open the
saved handover in the editor after validation. Prefer the workspace-aware editor
operation over URI links. Opening the handover is best effort: if the operation
is unavailable or fails, retain the clickable links and state that the user can
open the handover from the link. Never put a `vscode://` URI in the Markdown
artifact or final response.

## Validation

Before reporting success:

1. Confirm the handover file exists at the wrapper-supplied location.
2. Validate every local Markdown link in the handover, including the self-link,
   plan link and all current/previous discussion links.
3. Check headings, whitespace and accidental generated content.
4. Confirm no credentials, tokens, production data or secrets were copied.
5. Check every relevant nested Git repository status and preserve unrelated work.
6. Run the wrapper's project-specific validation, such as focused tests/builds,
   documentation diagnostics or `git diff --check`.
7. Open the saved handover in VS Code when possible.
8. Report verified evidence, unavailable validation, remaining risks and the
   three categories of clickable links.

Do not mark a phase complete merely because the handover describes it as
complete. The plan's stop gate and recorded evidence remain authoritative.

## Fallback when a specialised document-writing helper is unavailable

1. Resolve the discussion, plan and predecessor-paper links yourself.
2. Write the handover using the contract above at the wrapper-supplied path.
3. End the document with the required **Document Links** block.
4. Validate all links and formatting.
5. Attempt the VS Code editor-opening operation if available.
6. Return the saved handover, plan and discussion-paper links in the final reply.

## Examples

- `/mb-handover-create`
- `Create a handover from this discussion and implementation plan.`
- `Create a continuation handover and open it in the editor.`
