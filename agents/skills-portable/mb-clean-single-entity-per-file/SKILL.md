---
name: mb-clean-single-entity-per-file
description: 'Find and correct source files that define two or more top-level entities or types. Use for C# and TypeScript cleanup when classes, records, structs, interfaces, enums, type aliases, or similar declarations need one named entity per file, preserving namespaces, imports, exports, partial types, generated code, and runtime behavior.'
argument-hint: 'Name the project, folder, language, or files to scan; omit for a scoped repository audit'
user-invocable: true
---

# Keep One Top-Level Entity Per File

## Outcome

Bring the requested source scope to one primary top-level entity or type per
file. A split must preserve compilation, namespace and module behavior,
visibility, exports, declaration merging, reflection or discovery conventions,
and the repository's existing file layout. This is a structural cleanup, not a
reason to rename public APIs or redesign the code.

Use this skill for C# and TypeScript. Apply the same ownership rule to both
languages, while respecting their different language semantics.

## Scope and Definitions

Start from the user's named project, folder, file, language, or glob. If no
scope is named, ask for a project or folder before scanning a large repository.
Do not silently sweep generated output, dependencies, backups, build output, or
the whole repository when a narrower scope is available.

Count top-level declarations, not every nested declaration. Findings normally
include:

- C#: `class`, `record`, `struct`, `interface`, `enum`, and top-level delegate
  declarations. Include partial declarations as one type and inspect every
  part before deciding where the type belongs.
- TypeScript: `class`, `interface`, `type` alias, `enum`, and other top-level
  exported or module-owned type declarations. Treat a value declaration that
  is the module's implementation entry point as a separate concern; do not
  mechanically split harmless constants or helper functions unless the local
  project convention requires it.

Do not treat these as automatic findings:

- Nested types, local types, members, or overloads.
- A file containing one primary type plus intentionally colocated private
  helpers, unless the project convention explicitly requires every helper to
  move too.
- C# migration, designer, generated, source-generator, or tool-produced files.
- TypeScript declaration barrels, index files, ambient declaration files, or
  generated API/client output where colocation is part of the contract.
- Partial C# types until all partial files and their consumers have been
  checked.

When a file's purpose is unclear, report it as needing a decision rather than
forcing a split.

## Procedure

### 1. Orient

1. Read the repository's applicable instructions and the nearest cleanup or
   architecture skill.
2. Inspect the target project's language, namespace/module conventions, build
   files, and nearby examples of one-entity files.
3. Check version-control status before editing. Preserve unrelated user work.
4. Choose the smallest useful scan boundary and record the command or search
   pattern used so the result can be repeated.

### 2. Detect candidates

Search source files using syntax-aware tooling when available. Use repository
search only as a candidate finder, then inspect the declarations directly so
comments, strings, nested types, conditional compilation, and TypeScript
module syntax are not miscounted.

For each candidate, record:

- source path and language;
- every top-level entity and its current visibility/export status;
- namespace, imports/usings, file-scoped namespace, module declarations, and
  barrel exports;
- attributes, XML documentation, decorators, pragmas, nullable context, and
  conditional compilation attached to each declaration;
- partial declarations, declaration merging, generated markers, and consumers;
- the proposed destination filename and whether the destination already exists.

### 3. Report before editing

Present findings grouped by project or source folder. For each candidate state
the current file, declarations found, proposed files, and risk:

- **Low risk:** private or internal declarations with no discovery, export, or
  cross-project implications.
- **Medium risk:** exported/public declarations, namespace or import changes,
  barrel files, tests, or declaration merging.
- **High risk:** reflection or source-generator discovery, serialization,
  dependency injection registration, partial types, migrations, generated
  code, or a destination that conflicts with an existing type.

Do not apply a medium- or high-risk move without explicit confirmation. Even
for low-risk moves, pause if the target scope or naming convention is unclear.

### 4. Split one candidate at a time

For each confirmed candidate:

1. Choose the filename from the entity's exact source name, using the local
   casing and suffix conventions. Do not invent abbreviations or rename the
   entity as part of the move.
2. Move each entity with its documentation, attributes/decorators, pragmas,
   conditional-compilation directives, and required imports/usings. Keep
   namespace or module declarations correct for the destination.
3. Preserve C# file-scoped namespaces, accessibility, nullable context,
   `partial`, generic constraints, nested types, and assembly-level behavior.
4. Preserve TypeScript `export`/`default` semantics, type-only imports,
   decorators, declaration merging, side-effect imports, and module boundaries.
5. Update only references required by the file move: imports/usings, explicit
   project includes, barrel exports, test paths, generated-file manifests, and
   build or tooling configuration. Do not perform unrelated renames.
6. If the destination filename already exists, stop and report the collision;
   inspect whether it is the same partial/merged type, a duplicate definition,
   or a real conflict before choosing a resolution.
7. Delete the original file only after every declaration has a valid owner and
   the original file is no longer needed for module side effects or metadata.

If several declarations are intentionally coupled, keep them together only
when the local convention or language contract requires it, and record why the
one-entity rule was not applied.

### 5. Validate immediately

After each candidate or tightly related batch:

1. Run whitespace and repository diagnostics on the changed paths.
2. Run the narrowest language check available: the affected C# project build or
   tests, or the affected TypeScript project's typecheck/lint/tests.
3. Search again for the original multi-entity pattern in the scoped paths.
4. Verify that every new file is included by the project/build system and that
   no old import, using, export, reflection name, or test path still points at
   the original location.
5. For public, discovered, generated-adjacent, partial, or cross-project
   changes, run the repository's broader build and focused tests before calling
   the batch complete.

Do not use a green text search as the only proof: compilation or typechecking
must confirm that the move preserved semantics.

## Completion Criteria

The task is complete only when:

- every in-scope finding was reported before it was changed;
- each changed file contains at most one applicable top-level entity, or has a
  recorded language/project-specific exception;
- each entity has a file named according to its exact source name and local
  convention;
- namespaces, imports/usings, exports, declaration merging, partial parts,
  discovery, and build inclusion remain correct;
- generated files, migrations, barrels, and unrelated dirty work were left
  alone unless explicitly in scope;
- focused diagnostics, compilation/typechecking, and relevant tests pass;
- the final report states what moved, what was deliberately left alone, what
  was validated, and any unresolved collision or architectural risk.

## Final Report

Use plain language. List the original file and the resulting files, note any
exceptions or deferred candidates, and include the exact focused validation
that passed. Mention residual risks when runtime discovery, generated output,
partial types, declaration merging, or public module exports could not be
verified locally.