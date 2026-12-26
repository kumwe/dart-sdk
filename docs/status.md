# Current status

Historical baseline date: 2026-08-25

SDK stage: executable runtime foundation

Audited core: `kumwe/app@4e5083b3fe43790605ae5c6c5bf8e392f9822efc`

At the baseline date, core's default branch (`df715e39c6269c50c6f4c73d6fb32d1570917945`) had advanced
sixty commits past the audited commit. `api/openapi/kumwe-v1.json` gains the business-period family
(`/api/v1/business-periods` plus close/reopen); the remainder is localization, quality-gate, deployment and
Studio-integration work. A targeted re-audit of the authentication surface at head confirmed the audited picture
is unchanged: password login at `/administrator/login` and `/portal/login`, pre-issued bearer tokens only, no
mailer in `src/`, no self-registration and no `/api/v1/native/` resources. The audit pin is retained. The
localization changes (`LocalizedDefinitionText`, catalogue translation, wording administration) may move the
`CORE-LOCALIZATION-001` assessment and need a targeted re-audit before that row is trusted for adoption review.

## App RC12 business wire checks

The SDK verifies record, browse, history and discovery models against
[App generation 1.3.0 examples](https://github.com/kumwe/app/blob/master/api/openapi/generations/1.3.0/business-wire.json).
The [wire test](../test/business/business_wire_test.dart) checks the upstream fixture SHA-256 before using
the local copy. App checks the three record responses against serialized HTTP bodies and validates all
four examples against the [OpenAPI artifact](https://github.com/kumwe/app/blob/master/api/openapi/generations/1.3.0/openapi.json)
(SHA-256 `17c2bc2bc7a869bf2b7a1db4004dbf42a99e9fb0ee1df8fb250d4127d5bb2198`).

`KumweWorkflowDeclaration.immutableStates` and `KumweBusinessDefinition.postingDateField` expose read-only
and posting-period hints. Older documents without hints yield an empty list and a null field handle.
These checks cover the business models only. Native authorization and profile qualification remain separate gates.

## App RC1 probe observation

On 2026-12-13 we checked `kumwe/app` tag `v2.0.0-rc.1` at
[`94c80023cf4f4309ed41e3b8def4517a41b10969`](https://github.com/kumwe/app/tree/94c80023cf4f4309ed41e3b8def4517a41b10969).
The [generation index](https://github.com/kumwe/app/blob/94c80023cf4f4309ed41e3b8def4517a41b10969/api/openapi/generations.json)
selects REST generation `1.1.0`. Its [OpenAPI 3.1.0 artifact](https://github.com/kumwe/app/blob/94c80023cf4f4309ed41e3b8def4517a41b10969/api/openapi/generations/1.1.0/openapi.json)
has SHA-256 `bd27614d0631d0b2ec4b8bb4076afcbba930d702e29652c29f131c287be033d8`.
The older `api/openapi/kumwe-v1.json` describes generation `1.0.0`.

| Anonymous GET | RC1 result | SDK behavior |
| --- | --- | --- |
| [`/api/v1`](https://github.com/kumwe/app/blob/94c80023cf4f4309ed41e3b8def4517a41b10969/src/Http/Handler/ApiIndexHandler.php) | `Kumwe App`, `v1`, `available` | Returns the product as received |
| [`/health/live`](https://github.com/kumwe/app/blob/94c80023cf4f4309ed41e3b8def4517a41b10969/src/Http/Handler/LivenessHandler.php) | `Kumwe App`, `alive` | Returns a positive liveness result |

Both handlers and the artifact were unchanged at App commit `73d2e9c23d1d1792dd5452b5d02ccc08f6a8e6ee`.
The development SDK also accepts the historical `Kumwe CMS` spelling on both routes. Hosts comparing
`discovery.product` should handle both exact names. See [ADR 0009](decisions/0009-probe-identities.md).
The digest records the observation only. Caller-specific contracts keep their own generation and ETag checks.
Publishing a compatible SDK and recording that release for App finding `V2-DOC-002` remain outstanding.

## Programme status

This repository is parallel preparatory work for a **proposed Version 3 Native Client Platform**. It does not change
or provide completion evidence for Kumwe core Version 2, Gate A or Gate B. No Version 3 native-client programme or
gate is treated here as adopted. The recommended future core roadmap additions are a native-client
contract/SDK-readiness gate followed by a final parity-qualification gate; both would require core-owned evidence.

## Status vocabulary

| State | Meaning |
| --- | --- |
| Observed | Present in the pinned core source or an adopted SDK artifact |
| Partial | Useful implementation exists but the stated client contract is incomplete |
| Missing | No suitable public contract was found in the pinned core source |
| Proposed | Designed here, but not adopted by core and not authoritative |
| Deferred | Intentionally outside the current delivery profile |
| Blocked | Work depends on an unmet upstream or security prerequisite |

## Capability baseline

The table describes the historical audit and SDK proposals except where a targeted check is linked.

| Capability | State | Evidence or limitation |
| --- | --- | --- |
| Versioned REST root and OpenAPI 3.1 document | Observed | `/api/v1`; checked-in and caller-specific contracts |
| Generated business discovery/records | Observed | Policy-filtered generic route family |
| Business search and cursor pagination | Observed | Closed bounded query document |
| ETag/If-Match for business records | Observed | Strong `"vN"` preconditions |
| Complete management request/response schemas | Missing | Most audited operations lack response content; multiple input operations lack bodies |
| Stable problem-code registry | Proposed | Draft under `contracts/`, seeded from the 40 `urn:kumwe:problem:` type URIs observed at the audited commit, including the four dynamically constructed business idempotency codes |
| Uniform collection pagination | Proposed | Draft under `contracts/` extends the observed business cursor envelope; content remains capped at 100 without continuation |
| Consistent idempotency semantics | Proposed | Draft under `contracts/` declares the two observed ledgers per family; the shared 24-hour text still contradicts them in core |
| Native application authorization flow | Proposed | Draft under `contracts/` (authentication-link-first, ADR 0007; PKCE alternative, ADR 0006); core still exposes only pre-issued bearer tokens and password web login |
| Guest arrival and positioning lifecycle | Proposed | Draft under `contracts/` (`CORE-ACCOUNT-001`); core creates users only through administration and the CLI |
| Authenticated web-session handoff | Proposed | Draft under `contracts/` (`CORE-AUTH-002`); core mints web sessions only from password login |
| Core product identity accepted by the clients | Observed | [RC1 probe check](#app-rc1-probe-observation) and [SDK regression tests](../test/client/kumwe_client_test.dart) cover current and historical names |
| Native client bootstrap discovery | Proposed | Draft under `contracts/` (now advertising sign-in areas); core serves an API identity document but no native discovery resource |
| Media administration API | Missing | Public media fetch exists; management upload/list/delete is graphical |
| Business-security administration API | Missing | Organizations, memberships, policies and step-up administration are graphical |
| High-impact approval decision API | Missing by current design | Fresh browser session-bound step-up is required |
| Client-surface manifest | Proposed | Draft under `contracts/`; no core endpoint exists. The SDK now carries an executable interpreter for the proposed grammar, so the vocabulary is proven by a working consumer rather than by schema review alone |
| Arbitrary extension UI in native Flutter | Unsupported | Core extension routes/templates are server-side and not OpenAPI contributions |
| Headless public-site contract | Missing | Public pages are server-rendered through active Twig/theme infrastructure |
| Durable client change feed | Missing | Internal outbox/events are not a client API |
| Realtime client subscription | Missing | No SSE/WebSocket or push contract found |
| Offline sync | Deferred | Foundations exist; queue/delta/reconciliation and numbering decision do not |
| Dart SDK foundation | Partial | Pure-Dart transport, immutable JSON/HTTP values, bearer-provider boundary, Problem Details, discovery/health, OpenAPI cache/validation, proposal validation, tests and CI are implemented, plus exact-value types, idempotency/entity-tag primitives, HTTP-semantics retry classification, immutable execution context, the authorization-provider/credential-store ports, the authentication-link flow primitives (proof key, ticket, grant, login areas, account states, account directory, web-session handoff value) and the client-surface manifest interpreter. The runtime wave adds the sealed result kernel with the executable problem-registry reader, canonical JSON with digest binding, honest cursors/pages, the per-family mutation-semantics reader, canonical-byte mutation intents with ambiguous-keeps-intent outcomes, native discovery/token/web-session wire readers, the audit-grounded business models (definitions, budget-enforced query AST, records, mutation envelopes, history, approvals, operation status), the `KumweBusinessApi` transport over every observed business route, the `KumweSession` lifecycle (one silent refresh per rejection, single-flight rotation) and the authority-partitioned runtime cache, all under a cross-module abuse suite. Generated management resource clients and all authorization *endpoint* behavior remain blocked on core contract maturity |

## Gate status

The [public module test-ownership review](test-ownership.md) covers all 51 SDK
exports and their package/host boundaries. Its concrete lifecycle, response
resource, schema, JSON-depth, immutable-field and health-probe findings have
package-owned regressions. This is local client qualification; it does not
advance core contract adoption or cross-surface parity gates.

These gates are outcomes, not calendar phases. The separate [roadmap](roadmap.md) schedules work toward them.
They are local SDK gates, not names or statuses of current core programme gates.

| Gate | Exit condition | Status |
| --- | --- | --- |
| G0 — Honest baseline | Scope, decisions, requirements and proposal contracts agree | Drafted in this foundation |
| G1 — Core contract adoption | Core owns complete typed REST/errors/auth discovery and client-surface versions | Adoption package drafted under `contracts/`; blocked on upstream adoption |
| G2 — Generated SDK alpha | Reproducible invariant client passes contract fixtures | Foundation implemented, including the typed results, cursor pages and mutation receipts the generated client will sit on; generated resource client blocked on G1 |
| G3 — Dynamic runtime alpha | Runtime metadata and client-surface interpreter pass lifecycle fixtures | Business catalog/browse/search/record transport is implemented against the observed route family; the authority-partition cache primitive exists but is not yet wired into the transports, and the client-surface half stays blocked on G1 |
| G4 — Native authorization/context beta | Supported authorization-provider integration and context switching pass abuse tests | Session lifecycle, context binding checks and the first cross-module abuse suite are implemented behind the provider port; authorization endpoint behavior stays blocked on upstream auth adoption |
| G5 — Advertised profile parity | Every advertised profile passes cross-surface conformance | Not started |
| G6 — Stable release | Compatibility, package, documentation and release-evidence gates pass | Not started |

## Contradictions at the historical audit revision

- Core documentation calls its OpenAPI document authoritative while its own roadmap says generated REST schemas and
  stable problem codes remain outstanding.
- The shared OpenAPI idempotency header promises 24 hours, while the business-record runtime defaults to seven-day
  replay and thirty-day retention; custom extension actions still use one day.
- The ERP programme asks for equivalent UI/REST/OpenAPI/CLI/MCP outcomes, while high-impact approvals and several
  administrator functions lack native machine contracts. Those operations must remain outside advertised native
  profiles until core exposes equivalent APIs; a browser-only outcome cannot satisfy parity.
- The atomic multi-line document command exists in the application layer but is not exposed through the audited
  machine surfaces.
- Definition translations and semantic field presenters exist in core, but discovery exposes raw labels and JSON
  Schema rather than a locale-aware client presentation contract.

No SDK release may normalize these contradictions silently. Resolution belongs in the adoption process described in
[Contract lifecycle](contract-lifecycle.md).
