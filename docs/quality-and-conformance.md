# Quality and conformance

## Quality strategy

The SDK is qualified at three levels:

1. **contract correctness** — schemas, generated code and runtime interpretation match adopted bytes;
2. **behavioral correctness** — requests, values, failures, retries and lifecycle outcomes match core; and
3. **profile parity** — an advertised application profile can complete the same authorized use cases.

Unit coverage alone cannot establish any of these.

## Required checks

| Check | Purpose |
| --- | --- |
| Formatting and analyzer at strictest practical settings | Maintain a predictable public Dart surface |
| Public API diff | Prevent accidental breaking exports/signatures |
| JSON/JSON Schema validation | Keep proposals and adopted runtime documents closed and valid |
| Deterministic generation | Prove pinned inputs produce identical source |
| Unit/property tests | Exact values, identifiers, codecs, cursors and value equality |
| Schema fuzz tests | Reject malformed/deep/wide/unknown runtime documents safely |
| Fake transport tests | Headers, redirects, cancellation, media types, limits and redaction |
| Released-core integration | Verify real routing, context, policy, versions and errors |
| Extension lifecycle conformance | Activate/upgrade/disable/trust-loss cache and surface behavior |
| Mutation/retry tests | Timeout ambiguity, same-key replay, changed-body conflict and stale ETag |
| Downstream host fixtures | Prove the public SDK values are sufficient for the separately owned client conformance suite |
| Dependency/license/secret scans | Supply-chain and accidental credential controls |
| Package consumer smoke test | Verify a clean downstream package can compile and use the public API |

## Package-owned client boundaries

Portable SDK behavior, validation, request construction, canonical wire values,
and lifecycle conformance execute in this repository. Core retains its actual
routing, policy, persistence and server-authority tests; applications retain
concrete provider/storage/platform wiring and supported end-to-end scenarios.
An extracted PHP package's behavior suite does not replace client codec tests,
and client fixtures do not prove server behavior or proposal adoption.

The lifecycle audit started from SDK source
`88f4c82d575d65005fc75e367bff9f4e0f65d056` (40 test files). Focused source review
of the session, authorization-provider and HTTP transport boundaries found real
uncovered behaviors, now exercised by these package-owned tests:

| Boundary | Portable evidence |
| --- | --- |
| Session acquisition, expiry, context binding, one-refresh-only and terminal sign-out | `test/session/kumwe_session_test.dart` |
| Superseded interactive/silent results, current credential reference reuse, stale refresh errors and concurrent delayed 401 invalidation | `test/session/session_lifecycle_boundaries_test.dart` |
| HTTP request encoding and response policy | `test/transport/http_kumwe_transport_test.dart` |
| Declared-size refusal cancels an unconsumed response; chunk overflow cancels delivery; exact-size response succeeds | `test/transport/response_lifecycle_test.dart` |
| JSON value/object nesting at 128 levels and refusal at 129 | `test/json/kumwe_json_test.dart` |
| Gregorian calendar dates, whole-object dependent schemas, and safe refusal of malformed business schemas | `test/contract/json_schema_validator_test.dart`, `test/business/business_value_validator_test.dart` |
| [App 1.3.0 business examples](status.md#app-rc12-business-wire-checks), redacted records and rejection of invalid lock hints | `test/business/business_wire_test.dart` |
| Anonymous discovery and health routing, [RC1 and legacy identities](status.md#app-rc1-probe-observation), extra probe fields, malformed versions and statuses, and credential omission | `test/client/kumwe_client_test.dart` |

The first regression commit `cd4e699a9668c4abe145d56b6ac50e567218a57c`
demonstrates the three initial failures before production fixes. Additional
controlled interleavings cover the generation defects found during independent
review. All fixtures are synthetic and use public SDK APIs. The full suite runs
in SDK CI on minimum Dart 3.8.0 and stable Dart.

The subsequent independent source review covers all 51 exported modules in the
[test ownership inventory](test-ownership.md), records real package suites and
host boundaries, and identifies the additional calendar, dependent-schema,
malformed-fragment, depth, immutable-field and health-probe regressions. Every
public module change must update that inventory; automatic per-export coverage
enforcement is not claimed. No App test was removed: authoritative server tests
and actual SDK implementation tests protect different contracts.
Full profile parity and released-core integration remain the separate gates below.

Calendar checks follow the Gregorian month/year limits in
[RFC 3339 section 5.7](https://www.rfc-editor.org/rfc/rfc3339#section-5.7),
checking source fields before timezone conversion because
[Dart date parsing normalizes overflow](https://api.dart.dev/dart-core/DateTime/parse.html).
Timestamp validation also enforces hours 00–23, minutes 00–59, seconds 00–60,
optional dot followed by fractional digits, and a mandatory `Z`/`z` or signed
`HH:MM` offset with the same hour/minute bounds. `T`/`t` is the separator.
It rejects missing zones, overflow, basic/space/comma spellings and trailing
bytes. Original strings, arbitrary fractional precision and `-00:00` are
preserved; validation never converts the value to a normalized timestamp.

Second `60` is accepted only when the preceding `59`, converted by the supplied
offset, is UTC 23:59 on the last calendar day of a month. This preserves the
RFC's offset-shifted leap-second examples while refusing impossible placement.
The SDK does not consult IERS announcements or certify that an actual positive
or negative leap occurred on that date. This is an explicit local validation
limit, not complete historical timekeeping or protocol certification.
Whole-object dependent-schema checks implement the
[JSON Schema 2020-12 applicator](https://json-schema.org/draft/2020-12/json-schema-core#section-10.2.2.4).

## Contract fixtures

Core and SDK share fixture identities, not mutable copies. A fixture bundle includes:

- canonical request/success/problem examples per operation;
- unknown-field and bound violations;
- capability/context discovery;
- exact values and Unicode edge cases;
- business definition/view/action schemas;
- client-surface manifests for lifecycle states; and
- expected compatibility classification.

The SDK records the core release and bundle digest. Local proposal examples are development fixtures only.

When the adoption-package proposals become adopted contracts, their fixture bundles must additionally cover:

- every registry problem code with its declared statuses, retry class and typed extensions, plus an
  unknown-code instance handled as its status class;
- the authorization flow's misuse cases from [Security](security.md#native-authorization-misuse-cases),
  including link interception/forwarding, link expiry and reuse, address-enumeration probing, guest-capability
  escape, state mismatch, code replay, verifier mismatch, method downgrade, rotated-refresh reuse and
  web-session handoff misuse;
- discovery documents at both edges of the client-contract window and one outside it;
- per-family idempotency declarations exercised against replay, late-duplicate and refusal behavior for the
  general, business-record and custom-action ledgers; and
- cursor iteration across policy revocation, tampered-cursor refusal and page-size ceiling refusal.

## OpenAPI generation gate

Before an operation enters the invariant client:

1. path parameters are declared and required;
2. all request media types/bodies are typed;
3. every advertised success response has content/header schemas or is explicitly bodyless;
4. all actionable failures reference stable Problem Details contracts;
5. authentication and site/context binding are explicit;
6. concurrency/idempotency semantics are represented;
7. operation IDs are unique and compatibility-classified; and
8. references and supported JSON Schema features validate.

An operation that fails remains unavailable; the generator does not synthesize `Map<String, dynamic>` DTOs to
increase route counts.

## Runtime schema conformance

`ClientSurfaceInterpreter` reads the proposed grammar today. Its suite covers:

- object property and array item bounds, and every declared string, integer and identifier bound, measured at
  the ceiling as well as one past it so an off-by-one in the strict direction is visible;
- encoded-byte bounding before parsing, through the `interpretJson` entry point;
- a member present carrying an explicit `null`, which the closed grammar has no place for and which would
  otherwise read as an omission and defeat the per-kind prohibitions;
- optional presentation hints carrying non-text, refused rather than forgiven as unknown vocabulary;
- string length measured in code points, so a non-BMP label is not refused at half its bound;
- integers written with a fractional zero, which JSON Schema counts as integers;
- unknown keys, closed-object violations and unreadable schema identity or version;
- owner namespace escape on manifest, surface, screen and navigation identifiers;
- duplicate surface, screen, navigation, capability, operation and contract identifiers;
- dangling and cross-surface navigation-to-screen references;
- per-kind screen shape, including members a kind forbids;
- malformed locale tags and case-insensitive fallback;
- unknown required vocabulary failing its surface closed while sibling surfaces stay admitted;
- unknown optional presentation hints omitted with a notice, withdrawn when their surface is refused;
- executable-looking unknown properties, which the closed grammar refuses; and
- both shipped proposal examples interpreting with zero rejections and zero notices.

Every protection above is mutation-checked: reverting the null guard, the code-point length, the malformed-hint
refusal, the integral-number acceptance or the namespace check each turns the suite red.

Outstanding, and not claimed as covered: JSON nesting-depth bounds, which the JSON value layer owns;
widget-to-JSON-Schema value-family agreement, which needs an adopted business definition to compare against;
lifecycle generation and checksum mismatch, which needs the cache integration; policy omission and
mixed-context documents, which need a server; and deterministic canonical digest, which needs an adopted contract.

Two rules are deliberately stricter than the manifest JSON Schema read alone, because the contract is that schema
together with this repository's semantic rules: identifiers are unique within their scope, and every identifier
sits inside the owning package's namespace. `uniqueItems` by itself would admit two screens sharing an identifier
while differing elsewhere, which makes navigation resolution ambiguous. Adoption should tighten the schema to
match rather than relax the interpreter.

Valid manifests are decoded into immutable wire-level model snapshots. Flutter semantic and accessibility evidence
belongs to the separate client conformance suite.

## Cross-surface parity

For each advertised use case, fixtures compare authorized outcomes rather than presentation markup:

| Concern | Compared evidence |
| --- | --- |
| Discovery | Same visible definitions, fields, views, actions and relations |
| Read/query | Same exact values, ordering, cursors, omissions and aggregates |
| Mutation | Same authoritative version, audit actor, replay and failure code |
| Concurrency | Same stale-write refusal and current version evidence |
| Approval | Same adopted native remote result; a browser-only operation is excluded from the advertised profile and fails this parity row |
| Lifecycle | Same disappearance on disable/trust loss and return on reactivation |
| Localization | Same selected labels/fallback contract |
| Reports/exports | Same policy-filtered query identity and artifact authorization |

The server UI need not have the same pixels as Flutter. “One-to-one” means equivalent authorized capability and
outcome for the declared profile, plus documented presentation differences.

## Security and privacy tests

The abuse cases in [Security](security.md) are release-blocking for relevant features. Test fixtures place sentinel
values in tokens, secret fields and payloads, then assert they are absent from logs, exceptions, analytics hooks,
cache metadata and string representations.

Fuzzing targets JSON decoding, schema validation, exact decimal parsing, locale/identifier normalization, cursor
opacity, Problem Details extensions and redirect/origin handling.

## Performance and resource budgets

Budgets are established before beta for:

- maximum response and decompressed bytes;
- runtime schema parse/validation memory and duration;
- manifest validation and wire-level model construction;
- large bounded business pages and includes;
- cache size/eviction;
- export streaming memory; and
- downstream host fixture construction for contract maxima.

Tests use deterministic operation/memory bounds where possible rather than fragile wall-clock thresholds. A valid
maximum-size manifest must not make the UI unresponsive; the host may paginate/lazily construct semantic sections.

## Platform matrix

The stable package declares supported Dart versions and runs pure-Dart transport/model tests independently of
Flutter. The separate client owns Flutter versions and Linux, macOS, Windows, Android, and iOS qualification,
including secure storage, external authorization redirects, proxy/certificate behavior, downloads,
keyboard/accessibility, and application lifecycle.

## Evidence record

Each release report records:

- source and contract digests;
- exact commands/tool versions;
- supported core/platform matrix;
- passed, failed, skipped and not-applicable gates separately;
- fixture/artifact locations and checksums;
- profile conformance result; and
- bounded residual risks with owner.

No “green” summary may hide a skipped required check.
