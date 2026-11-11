---
name: mb-handover-create
description: "Create a detailed MachineBrains continuation handover from an architecture discussion and implementation plan. Use for handover documents, session continuation, implementation status transfer, previous discussion links, next-step instructions, and opening the saved handover in the VS Code editor."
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

Use this skill when work spans an architecture discussion and an implementation
plan, contains multiple completed or partial phases, has runtime/build/browser
evidence, or must be continued across sessions. Do not use it for a short status
reply, a code review, release notes or a new implementation plan.

## Inputs and discovery

1. Accept explicit discussion path(s), implementation-plan path, topic, output
   path and editor preference when supplied.
2. Otherwise resolve the active implementation plan from the conversation/editor
   context or the repository's canonical plan directory.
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

Before writing, establish these facts:

- date, branch and repository;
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
structure:

1. **Start Here**: purpose, date, repository, stop-gate status and first actions.
2. **Authoritative References**: current discussion, current plan and relevant
   predecessor papers, with labelled relative Markdown links.
3. **Current Outcome and Acceptance Target**: the user-visible or operational
   result and its real completion gate.
4. **Architecture and Ownership**: LDM/domain/project boundaries, contracts,
   mappings, persistence, security, lifecycle and the alternatives rejected.
5. **Progress Ledger**: separate completed/evidenced, partial, open and deferred
   work. Never convert a plan description or compile result into runtime proof.
6. **Implementation Inventory**: concrete files, symbols, projects, assets,
   migrations, seeders, tests and nested-repository ownership.
7. **Exact Next Steps**: numbered steps with anchor, ownership question, smallest
   edit/investigation, focused validation and stop condition.
8. **Validation and Operations**: real commands, runtime prerequisites, safe
   migration/startup procedures, browser routes and known infrastructure gaps.
9. **Do Not Do Next**: tempting actions that would violate ownership, security,
   persistence or replacement boundaries.
10. **Continuation Prompt**: a short copyable prompt naming the handover, plan,
    discussion papers and next focused stop gate.

### Required ending inside the handover

The final section of the saved handover must contain a **Document Links** block
with clickable labelled links to:

- the handover document itself;
- the current implementation plan; and
- every materially relevant current or previous discussion paper identified by
  the discovery step.

Use workspace-relative Markdown links. Do not use `file://`, `vscode://`, raw
filesystem paths, or links to secrets. The self-link may use the handover's
workspace-relative path from its documentation location.

## Final response and editor opening

After saving and validating the handover, the skill's final response must contain
clickable labelled links to the same three categories:

- **Handover**: the saved handover document;
- **Implementation plan**: the current plan;
- **Discussion papers**: the current paper and relevant previous papers.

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
