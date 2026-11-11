---
name: mb-commit-push-repositories
description: 'Review, commit and push changes across nested repositories in deepest-first order while preserving unrelated work and reviewing each repository boundary.'
argument-hint: 'Provide the commit message and repository scope'
user-invocable: true
---

# Commit And Push Nested Repositories

Use this workflow when a workspace contains nested repositories or submodules.
The repository-specific wrapper supplies local discovery, branch, remote and
validation rules.

## Before staging

1. Establish the workspace root, requested scope and commit message. If the
	message or path scope is ambiguous, ask before staging anything.
2. Discover every in-scope repository, including the root, nested repositories,
	submodules and worktrees. Exclude `.git` metadata, build output, dependency
	caches and backup copies that are not repositories.
3. Resolve repository depth and process the deepest repositories first. A child
	repository must be committed before its parent can record the resulting
	gitlink or nested-repository state.
4. For each repository, inspect status, branch, upstream, remotes, conflicts,
	detached HEAD state and diff statistics. Stop for conflicts, an unsuitable
	branch or remote, a missing upstream that would require guessing, or a
	surprising repository outside the requested scope.

## Review and commit

1. Inspect changed paths and the full diff for credentials, tokens, private keys,
	environment files, database dumps, generated output and unrelated user work.
2. Stage only the explicitly approved paths. Never use `git add -A` blindly and
	never stage a nested repository's internal files in its parent.
3. Recheck `git diff --cached --check` and the staged diff before committing.
4. Commit only when the staged content matches the requested scope. Do not reset,
	clean, revert, amend, force-push or rewrite history unless explicitly requested.

## Push and continue upward

1. Push the configured upstream without force-pushing and verify the result.
2. If authentication or non-fast-forward push fails, stop at that repository and
	report the exact reason. Do not continue upward while a child commit is not
	available remotely.
3. Reinspect the parent, stage only the intended child gitlink or repository
	update, then commit and push it before continuing to the next parent.
4. At the end, recheck every in-scope repository and report commits, branches,
	remotes, skipped repositories and exact stop reasons. Do not claim completion
	when a repository was skipped or a push was not verified.

Stop for conflicts, detached heads, missing upstreams, suspicious files,
authentication failures, non-fast-forward pushes or ambiguous staging scope. Never
reset, clean, revert unrelated work or stage blindly.

The adopting repository may add local remotes, branch, submodule or validation
rules. It must not weaken the review, preservation, ordering or push-verification
rules above.