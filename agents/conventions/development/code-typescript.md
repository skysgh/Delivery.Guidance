# Code Conventions

Apply these conventions when creating, reviewing, restructuring or refactoring code in a service client.

For the accessible explanation of the browser boundary and language decision, read [Selecting a Language and Framework](../../../IT/foundations/language-and-framework-selection.md).

## Purpose

Organise code consistently so that its structure, responsibilities and patterns are recognisable and predictable.

A developer should be able to infer:

- where code belongs;
- where related code will be found;
- what responsibility a type has; and
- how an unfamiliar part of the system is likely to work.

Consistency reduces the time and risk involved in understanding, navigating, reviewing and maintaining the system.

## Scope

Use TypeScript for front-end application development in the browser. Do not use TypeScript or its JavaScript output for production service-side code unless there is no adequate alternative and an explicit exception has been approved.

TypeScript is a development language and type-checking layer. It is compiled to JavaScript; the production runtime is therefore JavaScript in a browser or a JavaScript runtime such as Node.js. The resource policy applies to that runtime, not to the TypeScript syntax itself.

An exception for service-side TypeScript requires a representative benchmark against the supported .NET alternative, including CPU, memory, latency, throughput, startup, concurrency and operational maintenance. Record the reason, ownership, boundary and review condition.

Use TypeScript instead of untyped JavaScript for front-end code because its static analysis and structural type system expose many contract errors before runtime. This is a correctness and maintainability benefit; it does not make the generated runtime a different execution engine.

## Framework

Use Angular for the supported front-end application framework unless a repository binding explicitly authorises another framework.

## Principles

- Late retrieval reduces initial download and startup work.
- Persist durable data in an appropriate data store rather than browser memory alone.
- Keep browser bundles, network transfers, CPU work and memory use proportionate to the user task.
- Keep front-end contracts separate from service-side domain and persistence contracts.

## Angular component source layout

Keep normal Angular component source split by responsibility so the compiler can
assemble it without making the source itself a maintenance boundary:

- `name.component.ts` owns the component class and TypeScript behavior.
- `name.component.html` owns the component template through `templateUrl`.
- `name.component.scss` (or the repository's established stylesheet language)
  owns component-specific styles through `styleUrls` or the current Angular
  equivalent.

Do not use inline `template` or `styles` for ordinary production components.
Retain inline declarations only for a documented, narrowly justified exception.
Do not create an empty stylesheet merely to satisfy the pattern; a component
without component-specific styles may omit it. Keep one primary Angular
component, directive, pipe, service or other reusable entity per source file.

Name Angular files after their primary type, for example
`hub-app-tile.component.ts`, `hub-app-tile.component.html` and
`hub-app-tile.component.scss` for `HubAppTileComponent`. Do not rely on a folder
name as the only identity and do not use generic filenames such as
`tile.component.ts` for a named reusable component; generic filenames make search,
Solution Explorer navigation, diagnostics and refactoring less reliable. A
deliberately local, non-reusable structural wrapper may be an exception when the
reason is recorded.

Do not leave unexplained magic strings, integers, numbers, characters, booleans or
other semantic literals in production TypeScript. Use named constants, typed
contracts, enums, configuration, translation keys or policy objects owned at the
narrowest reusable boundary. Trivial language and algorithm values may remain
inline when their meaning is self-evident and local.

Do not use legacy `var`; use `const` by default and `let` only when reassignment is
required. Prefer a visible type annotation when inference would hide an important
boundary or make the value's contract unclear. Always use opening and closing braces
for `if`, `else`, `for`, `for...of`, `for...in`, `while`, `switch` cases and similar
control-flow blocks, even for one statement. The extra lines protect later edits and
make ownership and nesting visible.

## Files and primary types

Place one primary TypeScript type per file: one exported class, interface, type alias,
enum or other independently reusable declaration. The filename must match that
primary exported type, using the repository's established casing convention. For
example, `workspace-selector.component.ts` contains the primary
`WorkspaceSelectorComponent`, and `t.base.configuration.ts` contains the primary
`TBaseConfiguration` when the repository uses its type-prefix convention.

Small private helper types may remain in the same file only when they exist solely
to support the primary declaration. Do not combine unrelated exported interfaces,
aliases or classes in one file; separate files make consumer contracts discoverable,
make ownership clearer and let cleanup tooling detect drift.

## Responsibility names and pattern distinctions

Use the most specific accurate responsibility suffix. Names are teaching signals
that help a developer find the next related type:

`Service`, `Registry`, `Broker`, `Agent`, `Mediator`, `Handler`, `Command`,
`Query`, `Event`, `Factory`, `Builder`, `Presenter`, `Player`, `Coordinator`,
`Adapter`, `Resolver`, `Provider`, `Source`, `Validator` and `Result`.

- A **Broker** mediates access to a registered source, transport or provider. It
  owns query/save protocol, routing, paging and boundary failure translation;
  it does not own screen layout or domain orchestration.
- An **Agent** performs bounded work for an orchestrator or presenter, such as
  shaping a supplied result or coordinating one specialized capability. It may
  call a broker but is not a second broker or registry.
- A **Factory** chooses or creates one ready object/adapter from policy or
  configuration. A **Builder** accumulates validated parts/options and produces
  one complete object or definition. A factory answers “which object?”; a
  builder answers “how do these parts assemble?” Neither should hide network
  writes or become an application workflow.
- A **Command** represents an instruction to change state and is handled by one
  command handler/mediator. An **Event** is an immutable fact that already
  happened and may have many subscribers. Commands are imperative; events are
  past tense. A successful command may publish an event, but an event is not a
  disguised command.
- A **Mediator** dispatches a command/query/notification to a handler without
  the sender depending on the concrete receiver. A **Coordinator** owns a
  larger user-flow sequence and delegates data access and rendering to the
  established Broker/Presenter/Player boundaries.
- A **Presenter** owns presentation composition; a **Player** owns rendering
  interaction; neither fetches directly or saves. A **Resolver** chooses a
  registered capability; a **Provider** supplies a capability or external
  integration; a **Source** describes the registered data boundary.

Do not call every class a `Service`, call a Broker an Agent, or use a Factory
where a Builder/Resolver/Registry is the actual responsibility. When a new
noun is unavoidable, add a short boundary comment explaining the responsibility
and why the nearest established category does not fit.

## Sources

- [TypeScript Handbook, TypeScript for JavaScript Programmers](https://www.typescriptlang.org/docs/handbook/typescript-in-5-minutes.html): TypeScript adds a type system to JavaScript and reports type errors during development.
- [TypeScript Handbook, TypeScript for the Java/C# Programmer](https://www.typescriptlang.org/docs/handbook/typescript-in-5-minutes-oop.html): TypeScript's type system is erased when JavaScript is emitted, so TypeScript does not create a separate production runtime.
- [MDN, Introduction to JavaScript](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide/Introduction): JavaScript is used in browsers and also has server-side runtimes.
- [Node.js, Introduction](https://nodejs.org/en/learn/getting-started/introduction-to-nodejs): Node.js runs JavaScript on V8 and is designed around asynchronous I/O, but that does not remove CPU and memory costs.
- [AWS Well-Architected Cost Optimization](https://docs.aws.amazon.com/wellarchitected/latest/cost-optimization-pillar/welcome.html): resource consumption and cost are architectural concerns.


## patterns




### UX Flow patterns

A majority of UX Design Sequences can be decomposed as a series of commonly used patterns.

* Record Management
* Application
* Approval

Developing the framework for the patterns as reusable components reduces novelty and maintainance costs.

#### Record Management with BREA/ST 

An Orchestrator is used to request a data set from a Broker, the results of which are presented a List/Tree Presenter. 
Select informs the Orchestrator to use a Aggregate specific Broker to retrieve a single record which is rendered in a Read Presenter.
If the user decides to Edit the record, the Orchestrator informs the Broker to retrieve a VM for editing, which is presented in a Write Presenter.







