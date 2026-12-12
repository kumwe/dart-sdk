# ADR 0009: product identity during upgrades

- Status: Accepted
- Date: 2026-12-13

## Context

The [historical audit and App RC1](../status.md#app-rc1-probe-observation) returned different names on
the same discovery and liveness routes. A client accepting only one name fails on the other deployment.

## Decision

Both probes accept exactly `Kumwe App` and the historical `Kumwe CMS`. Discovery preserves the name
received. Keep the closed response fields, status and API version checks. Do not trim, case-fold or
match a prefix. Treat these anonymous responses as [protocol checks](../security.md#threats-and-controls)
only. The [core contract ownership decision](0003-core-owns-wire-contracts.md) still applies.

## Consequences

Hosts can update separately from the server. The [client tests](../../test/client/kumwe_client_test.dart)
cover both names and malformed inputs. Review removal of the historical spelling against the
[release matrix and deprecation policy](../compatibility-and-release.md#deprecation) before changing either probe.
