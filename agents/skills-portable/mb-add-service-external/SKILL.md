---
name: mb-add-service-external
description: 'Add a new external (third-party) service domain with one or more interchangeable providers: neutral contract, provider-specific implementations, configuration, secrets, discovery, listing metadata, legal attribution and licences, and cost-aware caching for paid or quota-limited services.'
argument-hint: 'Name the domain (for example News feeds) and the candidate providers'
user-invocable: true
---

# Add an External Service

## Routing gate

Use this route only when a capability consumes one or more third-party
providers. If it is entirely internal, skip this workflow and continue with
[`mb-add-service-backend`](../mb-add-service-backend/SKILL.md).

Use this reusable workflow when the platform needs to consume a third-party
service (a news feed, IP geolocation, address validation, mail delivery, maps,
payments, and similar) through one or more interchangeable providers. It is
repository-neutral: the repository binding supplies assembly names, base types,
attributes, configuration files and commands.

The workflow is ordered. Do not start implementing a step until the earlier
steps have either an answer or a recorded decision, because the usual failures
(a licence nobody recorded, a paid API called on every page view, a secret in
source control) come from skipping the early steps.

## Frank technical partnership

Be forthright. Before building, say plainly when a provider is a poor choice
(no free tier and no caching right, terms that forbid storing results, a package
with an unclear licence, an API that cannot be cached sensibly), and recommend
the stronger alternative. Do not simply endorse the requested provider list.

## Inputs to establish first

1. **Domain name** (singular business noun, for example `News`). It names the
   assembly, the configuration root, the constants and the folder.
2. **Provider list.** For each provider record: official name, API base URL,
   authentication scheme (key, key and secret, OAuth client credentials), whether
   an official NuGet package exists, free-tier limits, price per call or per month,
   rate limits, and the URL of the terms of service.
3. **Consumers.** Which application services or flows will call the neutral contract.
4. **Cardinality.** Does the platform use exactly one provider at a time (for
   example GeoIP: one active resolver) or several simultaneously (for example an
   aggregator reading several feeds)? This changes the registration mechanism
   (see Step 3).

## What good looks like (quality map)

Each quality below has one owning step. A finished domain can show evidence for
every row; a missing row is a defect, not a follow-up.

| Quality | Meaning | Owning step |
| --- | --- | --- |
| Discoverability | Providers, groups, licences and tests are found by contract-based discovery, never hand-wired. | 3, 6, 7 |
| Description | Every provider, group, property and licence has a human title and description, consistent across surfaces. | 4, 6 |
| Choice | An operator selects the provider by configuration with a safe `None` default; a person selects from a list through the platform's picker over a registered source, never a hard-coded list or drop-down. | 3, 4, 9A |
| Configuration | Typed, attributed, constant-keyed groups in a domain root plus provider subsections; visible in host config, example config and the configuration guide. | 4 |
| Secrets | Flagged, redacted, absent from the repository, documented for operators, carried by the deployment pipeline. | 5 |
| Attribution | The legal outcome per provider is recorded and implemented; display-time attribution travels with the data. | 7 |
| Abstraction | Consumers see only the neutral contract; no vendor type leaks; providers are swappable without consumer change. | 1, 2, 3 |
| Cost reduction | Cache-first, windows configurable and bounded by the provider's storage rights, single-flight, stale-if-error, quota guard. | 8 |
| Contract-driven design | Models and DTOs reuse the platform's structural contracts and vocabulary; schema, mapping and queryability follow the contract chain. | 1, 2A |
| Queryability | A service exposes governed `IQueryable` read surfaces by default; a non-queryable operation records its strong reason and keeps query composition at the owning boundary. | 1, 2A, 9A |
| Documentation and diagnostics | Documentation files are generated/enabled, meaningful comments teach the boundary, and warnings are treated as errors. | All implementation steps |
| Operability | Smoke test, startup diagnostics, secret-free logs, bounded retries. | 9 |

## Read first

1. [Platform service inventory](../../../DELIVERY.GUIDANCE/agents/conventions/development/platform-services.md):
   configuration, secrets, caching, diagnostics and discovery must be checked in
   that order. Record each as available, planned, not applicable or missing.
2. [Holistic development architecture](../../../DELIVERY.GUIDANCE/agents/conventions/development/component-architecture.md)
3. [Startup and discovery](../../../DELIVERY.GUIDANCE/agents/conventions/foundations/startup.md)
4. [Registry conventions](../../../DELIVERY.GUIDANCE/agents/conventions/development/registries.md)
5. [Dependencies](../../../DELIVERY.GUIDANCE/agents/conventions/development/dependencies.md)
6. [Repositories](../../../DELIVERY.GUIDANCE/agents/conventions/development/repositories.md),
   [Queryability](../../../DELIVERY.GUIDANCE/agents/conventions/foundations/iqueryable.md) and
   [Data protection](../../../DELIVERY.GUIDANCE/agents/conventions/foundations/data-protection.md)
   when the domain stores or discloses data (Step 2A, Step 7).
7. [Selection controls](../../../DELIVERY.GUIDANCE/agents/conventions/development/selection-controls.md) and
   [Named data access](../../../DELIVERY.GUIDANCE/agents/conventions/development/named-data-access.md)
   when a person chooses a provider or reads domain data in a client (Step 9A).
8. The repository binding (for BASE: [`base-add-service-external`](../base-add-service-external/SKILL.md)).

## Step 0: Provider due diligence (before any code)

For every provider read the **live** terms of service, privacy terms, API terms
and pricing page. Do not rely on memory or on what another integration needed.
Record the answers in the domain's implementation document.

| Question | Why it matters |
| --- | --- |
| Does the provider require **attribution** (visible credit, logo, link, "powered by")? Exact wording? | Legal obligation; the wording must be reproduced exactly and shown where the terms say. |
| Does the provider permit **caching or storing** results, and for how long? | Sets the upper bound of the cache window. Some forbid storage or demand deletion after a period. |
| Is **commercial use**, redistribution or display to third parties permitted on the plan in use? | A free plan may be non-commercial only. |
| What are the **rate limits and quotas**? What happens on breach (HTTP 429, billing, key suspension)? | Drives quota guards, back-off and cache sizing. |
| What is the **cost model** (free tier, per request, per seat, tiered)? | Paid or metered services require the aggressive caching in Step 8. |
| Is there an **official package**? What is its **licence**, maintenance state and supply-chain health? | An installed package needs a component-licence record (Step 7). Prefer plain HTTP for a thin API with one or two calls, so the platform owns less third-party surface. Use the package when it carries real protocol, signing or auth complexity. |
| What **content** does the service return (articles, images, maps, data sets) and who owns its copyright? | Content can need a copyright acknowledgement separate from the service attribution. |
| Where is the data **processed** (region, sub-processors) and does it include personal data? | Data-protection and disclosure obligations. |

If a package is considered, use the available NuGet tooling to review its
version, licence and vulnerabilities before adding it.

Stop and raise with the owner when a provider's terms conflict with the intended
use (for example no caching right on a paid per-call API).

## Batch-first implementation and validation

Treat the ordered steps below as compatible implementation batches, not as a
reason to compile or test after every file or small edit. Complete the contract,
provider wiring, configuration, metadata, legal records and related registrations
that share one ownership boundary before starting a validation gate. During a
batch, use language-service diagnostics, formatting, static shape checks and
local reasoning; defer compilation, migrations, runtime checks and broad tests
until the batch is structurally complete and the gate has a named question.

Prefer one late gate that can report multiple failures over midpoint commands
that each discover one missing registration, XML comment, mapping or type. If a
gate fails, collect its complete output, classify every failure attributable to
the batch, repair the known failures in one consolidated pass and rerun only
after that pass. Do not spend one compile/test cycle per error. Split the batch
only when ownership, dependency direction, security or destructive-action risk
changes. Continue through as many compatible steps as the current run can
complete rather than stopping for an interim progress prompt.

## Step 1: Define the neutral contract

1. Search for an existing contract in the platform that already expresses this
   capability. Do not create a near-duplicate.
2. Define the **provider-neutral contract** that consumers use. Its models are
   platform vocabulary, never provider types. No vendor DTO, enum, exception or
   SDK type crosses the contract. Build the models from the platform's
   **structural contracts** (key, title, description, media reference, enabled,
   classification, and so on) and its property vocabulary: search for the
   matching contract before naming a property, and do not invent a synonym
   (`IsUnlocked` beside an existing `Locked`, `Headline` beside `Title`). Follow
   the contract-driven chain in the holistic development architecture
   (contract, then extension method, then schema, then mapper) rather than
   starting from the vendor's JSON shape.
3. Decide the query surface before implementation. BASE/MB services are
   developed and offered as governed `IQueryable` surfaces unless there is a
   strong, recorded reason not to. When the external service returns durable
   or locally cached collections, expose queryability from the repository or
   catalogue boundary so callers can compose filtering, projection and limits
   without loading an unbounded collection first. The repository owns visibility
   and persistence restrictions; the application service projects to an
   intentional DTO; the controller owns transport and cost limits.
4. Record the exception when the service cannot honestly offer `IQueryable`.
   A raw remote request such as `LookupAsync(ip)` or `FetchArticleAsync(id)` is
   not an `IQueryable`: the provider owns execution, pagination, rate limits and
   billing, and pretending otherwise would hide network calls inside LINQ.
   In that case provide the narrowest typed operation, keep any locally stored
   result queryable through the normal repository/catalogue path, and document
   the provider limitation, bounded-result policy, authorization boundary and
   reason the queryable abstraction would be misleading.
5. Separate two roles when caching is needed:
   - the **raw provider contract**: one remote call, no caching, implemented once
     per provider;
   - the **cache-first facade**: the contract consumers inject. It wraps whichever
     provider is active, so caching behaviour is identical for every provider and
     keys include the provider name.
6. Give the contract `ProviderName` and `IsAvailable` (credentials present and
   usable) so diagnostics and smoke tests can ask the provider about itself.
7. Define a **provider-specific interface** per provider. It adds no members; it
   is only a unique, discoverable name that specialises the neutral contract
   (`IExampleProviderService : IDomainProviderService`).
8. Always provide a **Null provider**: the default when nothing is configured. It
   is a safe no-op (`IsAvailable = false`, empty results, one log line at most).
   Configuration `None` must be a valid, tested state.

### Code quality is part of the contract

Treat XML documentation as enabled and warnings as errors from the first edit.
Every new or materially changed public contract, base type, adapter, registry,
repository, mapper and security-sensitive branch gets a concise teaching
comment or XML `<remarks>` explaining its objective, neighbouring contract/data
flow, ownership, invariant and any non-obvious rejected alternative. Do not
silence a warning broadly; fix the introduced warning or record a narrow,
justified suppression using the repository's existing convention.

## Step 2: Create the domain assembly

- One assembly per domain, named for the domain, as a sibling of the other
  infrastructure capability assemblies of the owning LDM.
- It owns: provider implementations, provider-specific interfaces, the Null
  provider, the cache-first facade (if the facade is domain-specific), the domain
  configuration constants and groups, the licences and acknowledgements, the
  smoke test and the registration extension.
- The neutral contract and its models live in the LDM's contracts assembly so
  consumers never reference the provider assembly.
- Anything provider-independent **and reusable by other domains** (generic cache
  machinery, generic HTTP resilience) belongs in the shared core, not in the
  domain assembly. See Step 8 for the generalisation gate.
- Licences and acknowledgements for this domain's providers stay in the domain
  assembly. Do not add them to the core assembly, which would couple the core to
  optional providers.

Folder and namespace layout inside and across the assemblies is **not**
redefined here. Follow the repository's directory and namespace convention (for
the physical layout per assembly, the namespace root, plural category folders and
the known drift patterns) and re-check it with the repository's
directory-and-namespace cleanup workflow after scaffolding.

## Step 2A: Persisted data (only when the domain stores anything)

Most external-service domains start stateless. Decide explicitly, and record the
decision, whether any of the following is needed; if none is, write "no
persistence" and skip this step.

| Candidate | Typical reason | Note |
| --- | --- | --- |
| Durable result cache | Data that rarely changes and is expensive to re-fetch (addresses, geolocation databases) | Use only when the memory cache tiers in Step 8 are insufficient. Check the provider's storage right first. |
| Downloaded data set or run history | Providers that publish bulk files, refresh cadence, audit of downloads | Record each run (when, outcome, size) for operations. |
| Stored articles or items | The product shows or searches content later | Often forbidden or time-limited by terms; confirm in Step 0 before designing tables. |
| Provider/category reference data | A browsable list of providers, categories or topics | See reference data below. |
| Usage or spend ledger | Per-call pricing and a quota guard that must survive restart | Infrastructure-managed, not caller-supplied. |

When persistence is needed, do not reinvent it inside the domain. Use the
platform's established seams in this order, and read the repository's
implementation references rather than copying their rules here:

1. **Entity design**: contract-driven entities that reuse the structural
   contracts and base entity families. Storage, audit and classification fields are
   infrastructure-managed and never caller-supplied.
2. **Schema**: the contract-based extension-method seam in the persistence
   boundary (base-entity extension first, then shared-contract extensions, then
   relationship extensions, and a primitive `Define` extension only for a residual
   column). Never call the underlying ORM's fluent API directly from a schema
   class. Use migrations, never schema-creation shortcuts; seed external-infrastructure
   data idempotently at runtime, not through migration model data.
3. **Repository and queryability**: the domain's interface in the domain layer,
   the implementation in the persistence assembly, governed `IQueryable` reads
   exposed only through the repository; application services compose and project;
   controllers apply transport and cost limits. No direct database context access
   from the service or controller.
4. **Mapping**: explicit source-to-destination mapping for every property, with
   provider-translatable projections and startup validation. Wire models from the
   vendor are mapped once, at the provider boundary, into the neutral models.
5. **Reference data and enums**: a persisted enum or vocabulary (for example a
   provider list or a capability member) follows the repository's enum and
   reference-data convention, including its corresponding persisted reference data
   and migration. A provider-name constant used only as an attribute argument stays
   a string constant (Step 3); do not convert it to a persisted enum for
   convenience.
6. **Retention**: apply the retention and erasure rules to anything stored that
   derives from personal data (for example IP addresses sent to a lookup provider).

Prefer extending an existing domain repository family over creating a bespoke
base class. A registry (singleton, hydrated at startup) is not a repository: it
must not become a second source of truth for stored data.

## Step 3: Registration and discovery

Single active provider (default):

- Each provider implementation carries the platform's **conditional service
  definer**, which names a configuration key and the value that selects it.
  Discovery registers only the implementation whose value matches. The Null
  provider is marked as the default so it is chosen when the key is missing.
- All values come from constants. A provider name appears exactly once as a
  constant and is referenced everywhere else (attribute, licence, tests,
  `appsettings` documentation).
- Do not hand-register providers. If a provider is not discovered, diagnose the
  lifecycle marker, assembly eligibility and startup diagnostics first.
- The cache-first facade is registered explicitly only when it must wrap the
  selected provider and cannot itself be discovered without ambiguity; say why in
  a comment.

Several simultaneous providers:

- Declare the contract's cardinality as multiple, do **not** use the conditional
  definer to suppress providers, and register a registry that indexes providers
  by key and fails fast on blank or duplicate keys.

Either way, add a test that proves discovery selects the configured provider and
selects the Null provider when nothing is configured.

## Step 4: Configuration

Configuration has two layers, both defined with typed, attributed objects and
constants. There are no magic strings.

1. **Domain group** (the root): the section for the whole domain. It carries the
   provider selector and every provider-independent value: the selected
   implementation, cache enablement, cache windows, timeouts that apply to all
   providers, and any global quota guard.
2. **Provider groups** (subsections beneath the root): one per provider, holding
   only that provider's values: base URL override, timeout, credentials, plan
   identifiers, region.

Rules:

- Every group and every public property has descriptive metadata (title,
  description, default, whether it is rendered and whether it can change at
  runtime) so it is discoverable by configuration diagnostics and UX.
- The section paths are constants composed from a parent constant. Provider names
  are constants shared with the discovery attribute.
- The deployable configuration contract must be visible to operators who do not
  have source-code access: add **every new setting** to the host's checked-in
  `appsettings.json` and `appsettings.examples.json`, with an explanatory note
  beside each setting (purpose, safe/default value, valid choices, whether it is
  secret, and where an override belongs). Add environment-specific overrides to
  `appsettings.Development.json` or `appsettings.Integration.json` only when
  that environment intentionally differs; do not hide the base contract in an
  environment file. Update the configuration architecture document as well. A
  group or property that exists only in code, only in a provider assembly, or
  only in a secrets file is incomplete.
- Validate in the group (`Validate`) and have the provider constructor or
  availability check fail clearly (or report unavailable) when required values
  are missing. Never silently proceed with empty credentials against a paid API.
- Provider settings stay out of the neutral contract.

## Step 5: Secrets

- Each paid or keyed provider needs credentials. Typical shapes: one API key; key
  plus secret; client id plus client secret; account id plus licence key.
- Secret properties are flagged as secret, redacted in display, and never emitted
  by diagnostics, logs, exceptions or `ToString`. A safe-description method
  reports only presence (`ApiKeyConfigured=true`), never values.
- Committed configuration contains an empty value or a comment pointing to the
  local secrets store, never a real credential, never a "test" credential.
- For each secret, add a safe empty placeholder and an operator note to both
  host configuration files; the actual value belongs in user-secrets or the
  approved vault, not in either file.
- Local development reads from the developer secrets store; deployed environments
  read from the approved vault. Add the keys to the deployment secrets manifest so
  the promotion pipeline carries them. Record in the domain document exactly which
  keys an operator must set.
- Do not log request URLs that carry keys as query parameters; redact them.
- Do not expose a provider key to a browser unless the provider's model is an
  origin-restricted public key and the owner has explicitly approved it.

## Step 6: Listing metadata (title, description, icon)

Every provider (and the domain) must be listable: a human title, a description of
what it does, and an icon for catalogue, diagnostics and administration surfaces.

- Use the platform's **service, registry and repository description attributes**
  (title, description, optional glyph key) on the contract and on each provider
  implementation. Look for them before designing anything; if the repository has
  none, stop and raise the gap with the owner rather than inventing a descriptor
  inside a domain.
- Reuse the platform's existing property vocabulary for the words and the glyph
  (the same names its settings and configuration descriptors use). Do not coin new
  property names.
- **Stay theme agnostic.** The icon is a *semantic glyph key*: the meaning
  (`news`, `geo-location`), never a CSS class, never an icon-font name or prefix,
  never a font-family-qualified reference. The front end decides which glyph of
  which icon family draws the meaning, so replacing the icon font later changes
  one mapping, not every stored descriptor. The repository should validate keys
  and supply a default per component kind. Declare the domain's own meanings in a
  constants class inside the domain, not in the shared core.
- The title and description must match the configuration group metadata and the
  smoke-test metadata so the same provider is not described three ways.
- Discovery of these descriptors into a cached registry, and the front-end mapping
  from semantic key to glyph, are separate platform work. Declaring the attributes
  is required now; building those consumers is not part of adding a service.
  Record any key that awaits a front-end mapping.

## Step 7: Legal: attribution, licences and acknowledgements

This is mandatory and easy to forget. Complete it in the same change as the
provider, not afterwards.

For **each provider**, decide and record one of the outcomes below. "None
required" is a valid outcome, but it must be recorded with the evidence (terms URL
and date read) rather than assumed.

| Situation | Record to create |
| --- | --- |
| A third-party **package** is installed (SDK, client library) | A **component licence** record: name, package id, version in use, licence identifier, licence text, licence URL, project URL. Enabled only when that provider is the selected one. |
| The **service terms require attribution or credit**, or the provider deserves thanks | An **acknowledgement** record with the exact attribution text, how the service is used, source URL and terms URL. |
| The returned **content** carries third-party copyright (articles, images, map data) | A **copyright acknowledgement** with one entry per work or source and its rights metadata. |
| Terms require a **visible attribution at the point of display** | In addition to the credits record, make the consumer-facing DTO carry the attribution text and link so the UI can render it. A credits page alone does not satisfy that obligation. |
| None of the above | Record "no attribution or licence required", with the terms URL and the date reviewed, in the domain document. |

Rules:

- Records are discoverable definitions, so they appear in the credits and
  licensing catalogue without further wiring.
- They live in the **domain assembly**, not the core assembly.
- Enablement mirrors the provider selection: a licence for an unselected provider
  is not shown as in use.
- A licence text is the real text from the package or repository at the version
  used. Do not paraphrase.
- Add a test that every non-`None` provider option has a licence, an
  acknowledgement or a documented "none required" decision.

## Step 8: Cost and caching (mandatory for paid, metered or quota-limited services)

Paid services must be protected from accidental repeat spend. Free services with
quotas get the same treatment, because a quota is a price.

Design questions to answer in the domain document:

1. How fast does the underlying data change? (IP location: rarely. News list:
   minutes. Article body: almost never. Address: effectively never.)
2. What does the provider's licence allow us to store, and for how long? This caps
   every window below.
3. What are the cache units? For a list-and-item domain: the **list per category
   (and locale or page)** and the **item by id**, with separate windows, because
   lists go stale faster than items.
4. What is the policy on failure? Serve stale content for a bounded time rather
   than calling a failing paid API repeatedly (stale-if-error), and negative-cache
   "not found" briefly.

Requirements for the cache design:

- **Configurable windows** using the platform's existing short, medium and
  longer cache-duration vocabulary where it fits, with safe defaults and an
  upper bound enforced by validation. Do not invent a new duration category
  merely because this service has a new name.
- **Cache-first facade** so every provider is covered identically; the provider
  name is part of the key so switching providers cannot serve another provider's
  data.
- **Scope-safe keys**: include every dimension affecting visibility,
  authorization, classification, tenant/workspace, locale, provider, query
  variant or result shape. Prefer key-based separation within shared cache
  infrastructure rather than a separate physical cache per capability.
- **Single-flight**: concurrent misses for one key trigger one remote call.
- **Write consistency**: durable results are invalidated, updated, refreshed or
  invalidation-published only after a successful commit; failed writes must not
  populate the cache as if they succeeded.
- **Disable switch** for diagnosing provider drift, and a way to **clear by
  prefix** per domain.
- **Statistics**: hits, misses, entries, last refresh time per cache unit, exposed
  through diagnostics.
- **Rebuild**: when a list expires, rebuild it by one controlled refresh, and keep
  the previous snapshot available until the refresh succeeds.
- **Registry for list snapshots** when the domain has browsable lists: a singleton
  registry that holds snapshot metadata (provider, category, fetched-at,
  expires-at) and delegates storage to the platform's shared caching service, so
  there is one owner of lookup, duplicate and lifetime policy.
- **Quota guard** (optional but recommended for per-call pricing): a configurable
  daily or monthly budget that stops outbound calls and serves stale data with a
  warning when exhausted.
- **No-cache decision**: caching may be declined when provider terms,
  correctness, privacy or retention rules make it inappropriate, but the reason,
  freshness expectation and cost impact must be recorded.
- Local (per-instance) caching is acceptable for small, rarely changing data and
  when each instance paying once is tolerable. Use shared (distributed) tiers when
  several instances would multiply the cost, or when the data is expensive.

### Generalisation gate (do this before copying a cache a second time)

Look for an existing shared "provider result cache" in the platform. If the same
cache, hit/miss and prefix-clearing logic exists in several providers or domains,
the right outcome is one shared service that all of them use. Do not add another
copy.

The shared provider-result cache now exists in BASE. New external-service domains
must use it through a cache-first facade rather than copying cache logic into
providers. When a durable database cache is the right fit (as with Postal address
validation), select a governed `IProviderResultDurableStore` adapter from
configuration; retain repository ownership rather than creating a second
persistence path. The durable choice must be visible as a typed setting in both
host configuration files with operator notes. Postal is the reference:
`PostalProviderResultDurableStore` wraps the existing
`IPostalAddressCacheRepository`, selected by `StoreInDatabase` and
`CacheDurationDays`; do not bypass the repository with direct database access.

The generalisation sequence, which such a plan should follow, is deliberately
gated so that nothing existing is changed without proof.

1. **Inventory** every existing variant (what it caches, where, key shape,
   expiry source, counters, clear operations, failure behaviour). Put them in a
   table in the domain document.
2. **Extract the common requirement set** (key composition, window, single-flight,
   stats, clear by prefix, disable switch, stale-if-error, negative caching).
3. **Propose the shared contract and its home** and get the owner's approval
   before writing it. It must sit on the platform's existing shared caching
   service rather than create a fourth cache mechanism.
4. **Prove it on the new domain first.** The new domain is the first consumer, with
   focused unit tests for windows, single-flight, stale-if-error and clear.
5. **Write characterisation tests for the old consumers** (current hit/miss
   counts, expiry, clear, statistics shape) before touching them.
6. **Migrate old consumers one at a time**, keeping their public contract and
   configuration keys working. Run the characterisation tests at the late
   migration-batch gate after the consumers and replacement path are complete,
   not after each individual edit.
7. **Delete the duplicated code and every note describing it** only after all
   consumers have moved and the tests pass. Update the documentation.

If the evidence for a unifying pattern is not clear, stop after step 2 and report
the inventory instead of building speculatively.

## Step 9: Resilience and observability

- One named `HttpClient` per provider from the HTTP client factory, with a
  configured timeout. Never construct `HttpClient` directly in a long-lived
  service.
- Honour cancellation tokens. Honour rate-limit responses (retry-after) with
  bounded back-off; do not retry non-idempotent or billable calls blindly.
- Map provider failures to a neutral result (unavailable, rate-limited, invalid
  credentials, not found). Do not leak provider exception types.
- Log with structured, secret-free messages; use the repository's logger-message
  conventions.
- Register a **smoke test** that checks availability and one stable, cheap probe;
  mark its quota impact so schedulers do not run it casually.
- Contribute startup diagnostics so an operator can see which provider was
  selected and whether credentials are present.

## Step 9A: Consumption path and choice

The infrastructure contract is not the public surface. Decide, and record, how
the domain is consumed.

- **Server path**: transport endpoint, then application service, then the neutral
  contract (and repository where data is stored). The application service owns the
  use case, the DTO projection, authorisation and the display attribution fields.
  Controllers and clients never call the provider or the infrastructure contract
  directly. Define a permission for any endpoint, and do not expose raw provider
  responses.
- **Operator choice**: choosing the active provider is a configuration act (Step
  4). If the choice must be shown or changed in an administration surface, expose
  the provider list as a **registered, read-only source** (provider key, title,
  description, icon) rather than a hard-coded list.
- **Person choice** (for example choosing a news category or provider in a UI):
  use the platform's picker over a registered data source. Never add a drop-down
  or combobox for a list choice. If no source exists, create one (client-side and
  registered for a small static vocabulary; wired through the server first when it
  needs the backend). Do not claim a choice is server-sourced without verifying it.
- **Client data**: reads and writes go by registered key through the platform's
  one broker. Presenters and players never fetch or save.
- **Background refresh**: if the domain refreshes data on a schedule, register it
  through the platform's discovered scheduling contracts, make it idempotent,
  bound its frequency by the cache window and quota, and make sure a faulted
  background job cannot stop the host.

## Step 10: Tests

Minimum set (focused, cheap to repeat):

- discovery selects the configured provider and the Null default;
- configuration groups are discoverable and have complete metadata;
- secrets are redacted from safe descriptions;
- each provider's request building and response parsing against recorded sample
  payloads (no live calls in static tests);
- cache windows, single-flight, stale-if-error, disable switch and clear;
- licence and acknowledgement `Enabled` mirrors provider selection;
- every non-`None` provider has a licence, acknowledgement or documented "none
  required" decision.

Live provider calls belong in a clearly separated dynamic test category and must
be skippable when credentials are absent.

Run the ordinary test gate after the implementation batch is complete so one
invocation reports all available failures. Repair the batch's known failures
together before rerunning; do not move the gate earlier merely because one test
file or provider was added. Keep live-provider tests separate from this gate.

## Step 11: Completion checklist

- [ ] Terms of service read; decisions recorded with URLs and dates.
- [ ] Neutral contract, provider interface per provider, Null default.
- [ ] Discovery verified by test; no magic strings.
- [ ] Domain group and provider groups with metadata; host config, example config
      and configuration document updated.
- [ ] Credentials flagged secret, absent from committed files, operator keys
      documented, deployment manifest updated.
- [ ] Listing metadata: description attributes with a semantic, theme-neutral glyph
      key on the contract and every provider, or the gap recorded with the owner.
- [ ] Licence/acknowledgement/copyright decision recorded and implemented.
- [ ] Cache design recorded; windows configurable; shared service used when it
      exists, interim approach otherwise; no existing consumer changed here.
- [ ] Smoke test and diagnostics present.
- [ ] Persistence decision recorded (none, or entities, schema, repository,
      queryability, mapping and reference data done through the platform seams).
- [ ] Models use existing structural contracts and vocabulary; no synonym invented.
- [ ] Consumption path recorded; no drop-down for list choices; client data by
      registered key through the one broker.
- [ ] Folder and namespace layout checked against the repository convention.
- [ ] Architecture conformance workflow run on the finished slice.
- [ ] Focused tests pass; builds clean with warnings as errors.
- [ ] Teaching comments on every new contract, base type, adapter, registry and
      security-sensitive branch (objective, neighbours, ownership, invariant).
- [ ] Documentation generation is enabled and warnings are treated as errors;
      no introduced warning is hidden by a broad suppression.
- [ ] Domain implementation document written and linked.

## Reporting

Report the provider decisions (including any rejected provider and why), the
legal outcome for each provider, the cache design and window defaults, any gap
found (for example a missing descriptor attribute) and any follow-up that needs
an owner decision. Do not report completion while a checklist item is open.
