<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Roadmap

What may come next, and what would decide it. Nothing here is a
commitment or has a date; the SDK moves with the pain001 suite, one
`0.0.x` step at a time. Items are added here before they become work.

## Done in 0.0.96 (released 2026-12-08)

- In lockstep with pain001 0.0.96: CI tests against it, and the
  vendored conformance kit is unchanged.
- Suite Consistency runs the core's ecosystem check daily.

## Done in 0.0.95 (released 2026-12-06)

- In lockstep with pain001 0.0.95: CI tests against it, and the
  vendored conformance kit is unchanged.

## Done in 0.0.94 (released 2026-12-05)

- In lockstep with pain001 0.0.94: CI tests against it, and the
  vendored conformance kit is unchanged.

## Done in 0.0.93 (released 2026-12-04)

- In lockstep with pain001 0.0.93: CI tests against it, and the
  vendored conformance kit is unchanged.
- `KEYS.asc` trusts the key that signed the v0.0.92 tag.

## Done in 0.0.92 (released 2026-12-03)

- In lockstep with pain001 0.0.92: CI tests against it, and the
  vendored conformance kit is unchanged.
- CodeQL runs with `github/codeql-action` 4.39.5.

## Done in 0.0.91 (released 2026-11-25)

- In lockstep with pain001 0.0.91: CI tests against it, and the
  vendored conformance kit is unchanged.
- The manual builds with mkdocs-material 9.8.2 (GHSA-wxw8-4jgj-q85j).

## Done in 0.0.90 (released 2026-11-16)

- In lockstep with pain001 0.0.90: CI tested against it, a server that
  no longer answers its first parallel requests with HTTP 500.

## Done in 0.0.89 (released 2026-11-16)

- In lockstep with pain001 0.0.89: CI tested against it, and the
  vendored conformance kit was unchanged.
- The release notes' Checksums block lists `SHA256SUMS` itself.

## Done in 0.0.88

- Opt-in `RetryPolicy` for GET calls ([ADR 0004](adr/0004-opt-in-retries-for-idempotent-calls.md)).
- Response headers on `HttpResponse`.
- An installed CMake package config, tested by a consumer project
  ([ADR 0006](adr/0006-cmake-package-no-registry-yet.md)).
- One example per method, 100% line and branch coverage, Google
  Benchmark benchmarks, `make regression`, a tag-triggered release
  workflow and a rendered manual.

## Candidates

| Item | Why | What decides it |
| :--- | :--- | :--- |
| vcpkg port and Conan recipe | `find_package` without building from source | Demand from users; each registry's review of the port |
| Typed async-job calls (`/api/v1/generate/async`, status, download) | Today they need `request()` | Whether the async API is stable in core |
| A Windows CI build (MSVC) | The CMake has MSVC flags but nothing tests them | A user on Windows |
| A system nlohmann/json option for packagers | Distributions ship their own nlohmann/json | A distribution packaging the SDK |
| OSS-Fuzz | Continuous fuzzing beyond the 60 s per pull request | Acceptance by the OSS-Fuzz project |

## Not planned

- Payment logic in the client ([ADR 0001](adr/0001-thin-client-over-the-server.md)).
- Retrying POST requests ([ADR 0004](adr/0004-opt-in-retries-for-idempotent-calls.md)).
- A stable binary ABI before 1.0 ([ADR 0005](adr/0005-source-compatibility-not-abi-stability.md)).
