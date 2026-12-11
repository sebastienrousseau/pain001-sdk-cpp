<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Changelog

All notable changes to this project are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions
advance in `0.0.1` steps in lockstep with the pain001 suite.

## [0.0.98] - 2026-12-11

Release 0.0.98 in lockstep with the pain001 suite. Only `kSdkVersion`
(`0.0.98`) changed in `include/` and `src/`, so source compatibility
with `0.0.97` is preserved. The vendored conformance kit is unchanged.
CI runs against the latest published `pain001` 0.0.97 server
(`ci/server-requirements.in`).

### Changed

- Version `0.0.98` in `CMakeLists.txt`, `include/pain001/client.hpp`,
  `CITATION.cff`, `SECURITY.md`, `SUPPORT.md`, `Doxyfile`, `README.md`,
  `docs/index.md`, `docs/MIGRATION.md`, `docs/packaging.md`,
  `pkg/VERIFY.md`, `KEYS.asc`, `.github/ISSUE_TEMPLATE/bug_report.yml`,
  `tests/package/CMakeLists.txt`, `docs/releases/0.0.98.md`, and
  `releases/v0.0.98.md`.
- CI's conformance server pin moves from `pain001[api]==0.0.96` to
  `pain001[api]==0.0.97` in `ci/server-requirements.in` and hash-locked
  `ci/server-requirements.txt`.
- `README.md`, `.github/demo.gif` and `scripts/readme-check.sh` enforce
  the project-specific `cloudcdn.pro/pain001-sdk-cpp` logo and
  `demo-0.0.98.gif`, list all 14 ecosystem components individually, and
  include the canonical author copyright line.
- `.clusterfuzzlite/Dockerfile` updates `oss-fuzz-base/base-builder-rust`
  to digest `44ed96e` (Dependabot #22).

## [0.0.97] - 2026-12-11

Release 0.0.97 in lockstep with the pain001 suite. Only `kSdkVersion`
(`0.0.97`) changed in `include/` and `src/`, so source compatibility
with 0.0.96 is preserved. CI runs against the latest published `pain001`
0.0.96 server (`ci/server-requirements.in`).

### Added

- Tier L3 compliance manifest (`.compliance.yml`), Unix `PREFIX`/`DESTDIR`
  install contract (`GNUmakefile`), `pkg/` distribution and SLSA
  verification guides (`pkg/README.md`, `pkg/VERIFY.md`), and
  [`docs/MIGRATION.md`](docs/MIGRATION.md).
- ClusterFuzzLite PR fuzzing (`.clusterfuzzlite/`, `ossfuzz` engine mode
  in `fuzz/CMakeLists.txt`, and `.github/workflows/cflite-pr.yml`) in
  `code-change` mode over `response_fuzzer` and `error_fuzzer`.
- Dependency advisory auditing (`.github/workflows/audit.yml` with
  checksum-verified OSV-Scanner v2.7.1 and `scripts/osv-check.py` over
  every pinned CMake `FetchContent` release tag), plus a committed
  dependency baseline (`dependency-baseline.json` and
  `scripts/dependency-gate.py`).
- Reproducible static-library and archive verification
  (`make reproducible` and `scripts/check-reproducible.sh`), README Quick
  Start C++ compile verification (`scripts/readme-snippets.sh`), manual
  footer verification (`scripts/check-site-footer.sh`), and a CI
  `.devcontainer` Docker build smoke job.

### Changed

- Version `0.0.97` in `CMakeLists.txt`, `include/pain001/client.hpp`,
  `CITATION.cff`, `SECURITY.md`, `SUPPORT.md`, `Doxyfile`, `README.md`,
  `docs/index.md`, `docs/packaging.md`, `KEYS.asc`,
  `.github/ISSUE_TEMPLATE/bug_report.yml`, `tests/package/CMakeLists.txt`,
  and `docs/releases/0.0.97.md`.
- `README.md` serves the visual demo GIF from `cloudcdn.pro`, adds the
  minimum-toolchain policy matrix in `## Requirements`, and links the
  family implementation plan and migration guide.

## [0.0.96] - 2026-12-08

Release 0.0.96 in lockstep with the pain001 suite. Nothing changed in
the client since 0.0.95 beyond the version. The vendored conformance
kit is unchanged: core's `conformance/` is identical between 0.0.95 and
0.0.96. CI runs against the pain001 0.0.96 server, pinned in
`ci/server-requirements.in`.

### Added

- Suite Consistency (`.github/workflows/suite-consistency.yml`), the
  workflow every other pain001 family repository already carries. It
  runs the core's ecosystem check, pinned at `54a865e` (the pain001
  0.0.96 release), daily and on dispatch, and fails when a family
  publication (signed release, checksums, registry package, image or
  website) is missing or disagrees with the suite version. Rendered by
  pain001's `scripts/render_ecosystem_workflows.py`, not edited here.

### Changed

- `KEYS.asc` trusts the maintainer's second Secretive key on
  rousseau-mbp-m1 (SHA256:E8VFg7zU...), as pain001.com's
  `.github/allowed_signers` does. Without it, a tag signed with that
  key fails the release workflow's tag check ("No principal
  matched"), as pain001-sdk-go's v0.0.96 release did.
- Version 0.0.96 in every version-bearing file, in lockstep with the
  pain001 suite; `kSdkVersion`, and so the `User-Agent`, follow.
- CI's conformance server moves to pain001[api]==0.0.96; its lock also
  moves uvicorn 0.54.0 to 0.56.0, since core 0.0.96's `api` extra
  requires `uvicorn >= 0.55.0`.
- The docs-lint workflow takes actions/setup-node 7.2.0 (Dependabot
  #20).

## [0.0.95] - 2026-12-06

Release 0.0.95 in lockstep with the pain001 suite. Nothing changed in
this repository since 0.0.94 beyond the version. The vendored
conformance kit is unchanged: core's `conformance/` is identical between
0.0.94 and 0.0.95. CI runs against the pain001 0.0.95 server, pinned in
`ci/server-requirements.in`.

### Changed

- Version 0.0.95 in every version-bearing file, in lockstep with the
  pain001 suite; `kSdkVersion`, and so the `User-Agent`, follow.

## [0.0.94] - 2026-12-05

Release 0.0.94 in lockstep with the pain001 suite. Nothing changed in
this repository since 0.0.93 beyond the version. The vendored
conformance kit is unchanged: core's `conformance/` is identical between
0.0.93 and 0.0.94. CI runs against the pain001 0.0.94 server, pinned in
`ci/server-requirements.in`.

### Changed

- Version 0.0.94 in every version-bearing file, in lockstep with the
  pain001 suite; `kSdkVersion`, and so the `User-Agent`, follow.

## [0.0.93] - 2026-12-04

Release 0.0.93 in lockstep with the pain001 suite. The vendored
conformance kit is unchanged: core's `conformance/` is identical between
0.0.92 and 0.0.93. CI runs against the pain001 0.0.93 server, pinned in
`ci/server-requirements.in`.

### Changed

- Version 0.0.93 in every version-bearing file, in lockstep with the
  pain001 suite; `kSdkVersion`, and so the `User-Agent`, follow.

- `KEYS.asc` trusts a third maintainer signing key,
  `SHA256:YW6A305mrqvkDIkp1SY4E3K3kUlgnQx3vm3pSoYfu/0`
  (ECDSA P-256, held in Secretive on rousseau-mb-neo). It signed the
  v0.0.92 tag but was not in the key list at that commit, so
  `git verify-tag v0.0.92` fails against the `KEYS.asc` the tag points
  at and succeeds against this one.

## [0.0.92] - 2026-12-03

Release 0.0.92 in lockstep with the pain001 suite. The vendored
conformance kit is unchanged: core's `conformance/` is identical between
0.0.91 and 0.0.92. CI runs against the pain001 0.0.92 server, pinned in
`ci/server-requirements.in`.

### Changed

- Version 0.0.92 in every version-bearing file, in lockstep with the
  pain001 suite; `kSdkVersion`, and so the `User-Agent`, follow.
- CI actions: `github/codeql-action` 4.39.5, pinned by commit SHA.

## [0.0.91] - 2026-11-25

In lockstep with pain001 0.0.91. The vendored conformance kit is
unchanged: core's `conformance/` is identical between 0.0.90 and 0.0.91.
CI runs against the pain001 0.0.91 server, pinned in
`ci/server-requirements.in`.

### Changed

- Version 0.0.91 in every version-bearing file, in lockstep with the
  pain001 suite; `kSdkVersion`, and so the `User-Agent`, follow.
- CI actions: `github/codeql-action` 4.39.4 and `ossf/scorecard-action`
  2.6.0, each pinned by commit SHA.
- Dependabot now watches `docs/requirements.txt`, the manual's
  hash-locked MkDocs build, which it had not covered.
- The manual's `certifi` moves to 2026.11.20 (was 2026.10.23).

### Security

- The manual builds with mkdocs-material 9.8.2 (from 9.7.7), which
  fixes GHSA-wxw8-4jgj-q85j in its privacy plugin, and
  pymdown-extensions 13.1.2; `docs/requirements.in` now requires
  pymdown-extensions `>=13.1.1`.

## [0.0.90] - 2026-11-16

In lockstep with pain001 0.0.90.

### Changed

- CI tests against pain001 0.0.90 (`ci/server-requirements.in`), which
  fixes a race in core's `lazy_module` that made a freshly started
  `pain001 serve` answer its first parallel requests with HTTP 500.
  The vendored conformance kit is unchanged: core's `conformance/` is
  identical between 0.0.88 and 0.0.90.
- Version 0.0.90 in every version-bearing file, in lockstep with the
  pain001 suite; `kSdkVersion`, and so the `User-Agent`, follow.

## [0.0.89] - 2026-11-16

In lockstep with pain001 0.0.89.

### Changed

- CI tests against pain001 0.0.89, the release this SDK ships with
  (`ci/server-requirements.in`). The vendored conformance kit is
  unchanged from 0.0.88.
- Version 0.0.89 in every version-bearing file, in lockstep with the
  pain001 suite; `kSdkVersion`, and so the `User-Agent`, follow.

### Fixed

- The release notes' Checksums block lists `SHA256SUMS` itself, as
  it is an attached asset; the 0.0.88 notes left it out, and the
  family's ecosystem audit requires every asset to be listed.

## [0.0.88] - 2026-11-14

The first release, in lockstep with the pain001 suite.

### Added

- `pain001::Client` (C++17, `include/pain001/client.hpp`) for the pain001
  REST API: `health`, `validate`, `generate`, `check`, `faces`,
  `project_face` and the low-level `request`, returning typed structs.
- `RowError` (`field`, `message`, `value`) for the row errors in
  `ValidationResponse::errors` and `GenerateResponse::validation_errors`.
- `ApiError` (HTTP status and parsed `detail`, with `validation_errors()`
  for 422 items) and `TransportError`, both under `pain001::Error`.
- A libcurl transport with RAII ownership of every handle, and a
  `Transport` interface for other HTTP stacks and test doubles.
- The conformance kit vendored from core in `conformance/`, pinned by
  `conformance/SHA256SUMS`, with a GoogleTest runner that sends every
  case through `Client::request`, typed tests per method, and unit tests
  that need no server.
- `GenerationRefused`, an `ApiError` (status 422) that `generate` throws
  when the server refuses the data, as pain001 0.0.87 does: `response()`
  is the decoded `GenerateResponse`, so the `validation_errors` and
  `scheme_violations` findings stay typed. A 422 for a malformed request
  is still a plain `ApiError`. A returned `GenerateResponse` always
  carries the XML.
- Conformance kit 2 from pain001 0.0.87: 14 cases, with
  `generate-refused-rows`, `generate-refused-scheme`, `validate-bad-lei`
  and `validate-chaps-purpose-required`, and their fixtures.
- `examples/basic.cpp`: generate a pain.001.001.09 file from the kit's
  credit-transfer fixture.
- A README demo, `.github/demo.gif`, rendered by `make demo` from the
  VHS tape `.github/demo.tape`: the example generates a pain.001.001.09
  file from the kit's credit-transfer fixture and shows the server's
  refusal of the bad-IBAN fixture, against a `pain001 serve` started on
  loopback from `PAIN001_SERVER`.
- CMake build (nlohmann/json 3.12.0 and GoogleTest 1.18.0 by
  `FetchContent`, pinned by SHA-256), a `make check` gate, CI with lint,
  GCC and sanitizer builds and a conformance job against a hash-pinned
  `pain001[api]==0.0.86` server.
- libFuzzer targets in `fuzz/` for response decoding
  (`pain001_fuzz_response`) and error mapping (`pain001_fuzz_error`),
  driven through a canned `Transport`, with a seed corpus and a JSON
  dictionary. They check that only `ApiError`, `GenerationRefused` and
  `TransportError` escape, and that `ApiError::what()` never carries the
  server's detail. `PAIN001_SDK_BUILD_FUZZERS` (off by default) builds
  them; `make check` replays the seeds and `make fuzz` fuzzes. A `Fuzz`
  workflow runs each target for 60 seconds under ASan and UBSan on every
  pull request.
- `scripts/verify-release-versions`, run by `make check` and the CI lint
  job, fails when `include/pain001/client.hpp`, `CITATION.cff`,
  `SECURITY.md`, the README install snippet, `KEYS.asc` or the bug
  report template disagree with the version in `CMakeLists.txt`.

- `RetryPolicy` (`ClientOptions::retry`, unset by default): opt-in
  retries for `health()`, `faces()` and `request()` with GET, on no
  response, 429 and 503, with exponential backoff, full jitter and
  `Retry-After`; POST is never retried (docs/adr/0004).
- `HttpResponse::headers` and `HttpResponse::header(name)`; the libcurl
  transport collects response headers.
- Install rules and a CMake package config: `find_package(pain001_sdk
  0.0.88 CONFIG)` and `pain001::sdk` from an installed prefix, tested by
  `make package-test` in CI.
- An example per public method (`health`, `validate`, `check`,
  `faces`, `project_face`, `raw_request`, `errors`, `timeouts_retries`,
  `api_key`, beside `basic`), all run by `make examples` in CI against a
  server started with an API key.
- Google Benchmark benchmarks (`PAIN001_SDK_BUILD_BENCHMARKS`, off by
  default): client-side cost and a loopback round trip per method;
  `make bench`, smoke-run in CI; results in docs/BENCHMARKS.md.
- `make coverage`: 100% line and branch coverage of `include/` and
  `src/`, enforced in CI, with inline exclusions only (one).
- `make complexity`: cyclomatic, cognitive, Halstead and length
  ceilings per function (rust-code-analysis), enforced in CI.
- `make regression`: installs, starts and stops a pinned server and
  runs every gate against it; a CI job runs it.
- A tag-triggered release workflow with a dry run: source archive,
  CycloneDX SBOM, SHA256SUMS, build provenance attestation and the
  GitHub release. No package registry.
- An API compatibility check against the last tag
  (abi-compliance-checker, source compatibility; docs/adr/0005).
- A user manual (MkDocs Material) with a Doxygen API reference, built
  strictly in CI and deployed to GitHub Pages from main; every public
  member of the header is documented.
- DEVELOPMENT.md, GOVERNANCE.md, SUPPORT.md, docs/ARCHITECTURE.md,
  docs/ROADMAP.md, docs/packaging.md and decision records in
  docs/adr/; the ecosystem comparison now covers all five SDKs.
- REUSE compliance (REUSE.toml, LICENSES/), codespell, a README
  template check and lychee in the docs-lint workflow;
  `.editorconfig`, `.pre-commit-config.yaml` and a devcontainer.

### Changed

- CI tests against pain001 0.0.88, the release this SDK ships with
  (`ci/server-requirements.in`).
- Version 0.0.88 in every version-bearing file, the first tagged
  release of this SDK (0.0.87 was prepared but never tagged).
- The CI conformance job starts the server with a synthetic
  `PAIN001_API_KEY`, so the kit, the typed tests and the examples go
  through bearer authentication.

### Fixed

- `generate` returned a `GenerateResponse` without the XML when a 2xx
  reply had `success` not true or no `xml`, against the header's promise
  that a returned response always carries it. It now throws the new
  `NoDocument` (a `TransportError`), as the Go SDK returns
  `ErrNoDocument` and the Rust SDK `Error::Decode`. The fuzz targets now
  check the promise.
- A count in a response (`total_rows`, `valid_rows`, `invalid_rows`,
  `errors`, `warnings`, and the `LossReport` counts) that does not fit
  `std::int64_t` is now a `TransportError` ("unexpected shape"). Before,
  a float such as `1e300` was converted with undefined behaviour, and an
  integer above `INT64_MAX` wrapped to a negative count. Found by the
  response fuzz target.
