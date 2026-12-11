<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Migration guide

How to move existing C++ callers onto `pain001-sdk-cpp` and how to
upgrade across `0.0.x` releases.

## Migrating from raw `libcurl` + manual JSON parsing

C++ applications calling `pain001 serve` directly with `curl_easy_*` and
ad-hoc JSON parsing typically repeat handle cleanup, `http`/`https`
protocol restrictions, header-injection checks on `Authorization`, and
`422` refusal decoding.

| Raw `libcurl` pattern | `pain001-sdk-cpp` replacement |
| :--- | :--- |
| Manual `CURL*` handle lifecycle and `curl_slist` | RAII `pain001::Client` (`std::unique_ptr` cleanup, thread-compatible per instance) |
| `POST /api/v1/ui/generate` | `client.generate(csv, "payments.csv", pain001::message_type::kPain00100109)` |
| `POST /api/v1/ui/validate` | `client.validate(csv, "payments.csv", pain001::message_type::kPain00100109, "sepa-sct")` |
| `POST /api/v1/check` | `client.check(xml, "sepa-sct", "sepa")` |
| `Authorization: Bearer <key>` | `ClientOptions::api_key` (rejects CR, LF and NUL) |
| Manual `422` refusal handling | `catch (const pain001::GenerationRefused& r)` (`r.response().validation_errors`) |
| Custom GET retry loop | `ClientOptions::retry = pain001::RetryPolicy{}` (`GET` only; `POST` is never retried) |
| Custom HTTP stack (Boost.Beast, Qt, mock) | `pain001::Client(options, std::make_unique<MyTransport>())` |

### Before (raw `libcurl`)

```cpp
CURL* curl = curl_easy_init();
curl_easy_setopt(curl, CURLOPT_URL, "http://127.0.0.1:8000/api/v1/ui/generate");
// manual header list, write callback, timeout, HTTP status check, curl_easy_cleanup...
```

### After (`pain001-sdk-cpp`)

```cpp
#include "pain001/client.hpp"

pain001::Client client({"http://127.0.0.1:8000", api_key, std::chrono::seconds(30)});
const auto generated =
    client.generate(csv, "payments.csv", pain001::message_type::kPain00100109);
```

## Migrating from OpenAPI-generated C++ clients

OpenAPI C++ generators emit dozens of model files, require heavy HTTP
frameworks (CppRestSDK or Pistache), and collapse `422` row/scheme
refusals into untyped status exceptions.

1. Link `pain001::sdk` via CMake `FetchContent` or
   `find_package(pain001_sdk 0.0.98 CONFIG REQUIRED)`.
2. Include the single public header `#include "pain001/client.hpp"`.
3. Catch `pain001::GenerationRefused` before `pain001::ApiError` so
   refused payment batches expose `refused.response().validation_errors`
   and `scheme_violations`, while `ApiError::what()` omits rejected
   payment values from logs.

## Upgrading between `0.0.x` releases

- Versions advance in `0.0.1` lockstep with the `pain001` suite.
- Update `GIT_TAG v0.0.98` in `FetchContent_Declare` or
  `find_package(pain001_sdk 0.0.98 CONFIG REQUIRED)` (`ExactVersion` is
  enforced while pre-`1.0`).
- The SDK guarantees **source compatibility** checked in CI against the
  previous tag (`scripts/api-check.sh`), not binary ABI stability
  ([ADR 0005](adr/0005-source-compatibility-not-abi-stability.md));
  rebuild downstream targets against each new release.
