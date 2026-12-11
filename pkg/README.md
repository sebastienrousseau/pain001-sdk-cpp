<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# pkg/

Distribution channels for `pain001-sdk-cpp`, one row per format.

| Format | Status | Where |
| :--- | :--- | :--- |
| GitHub release (`pain001-sdk-cpp-<version>.tar.gz`, CycloneDX SBOM, `SHA256SUMS`, SLSA Build Level 2 provenance) | Shipped on every signed tag `v<version>` | `.github/workflows/release.yml`, `scripts/sbom.py` |
| CMake package (`FetchContent`, `add_subdirectory`, `find_package(pain001_sdk CONFIG)`) | Supported and tested in CI (`make package-test`) | `CMakeLists.txt`, `cmake/pain001_sdkConfig.cmake.in` |
| Static library and `musl` toolchains | Builds `libpain001_sdk.a` by default (`BUILD_SHARED_LIBS=ON` optional) and compiles under glibc and `musl` C++17 toolchains; ships no standalone static binary executable because this repository is a library | `CMakeLists.txt` |
| vcpkg, Conan | Not submitted yet ([ADR 0006](../docs/adr/0006-cmake-package-no-registry-yet.md)) | [docs/packaging.md](../docs/packaging.md) |
| Container image | Not published: this repository is a C++ library, not a daemon (`.devcontainer/` and `.clusterfuzzlite/` are development and fuzzing images only) | [docs/packaging.md](../docs/packaging.md) |
| deb, rpm, Homebrew, AUR, Nix, Repology | Not packaged standalone: downstream C++ projects build from the release archive or CMake `FetchContent`, so Repology does not track a standalone package | [docs/packaging.md](../docs/packaging.md) |
| Shell completions and manpage | Not applicable: no CLI executable exists in this library | `GNUmakefile` |

- [VERIFY.md](VERIFY.md): how to verify a signed tag, release source archive, CycloneDX SBOM, SLSA provenance attestation, and commit.
- [docs/packaging.md](../docs/packaging.md): notes for distribution maintainers (licence grant, C++17 and CMake 3.20 floor, SHA-256 archive pins, offline builds, reproducible builds).
