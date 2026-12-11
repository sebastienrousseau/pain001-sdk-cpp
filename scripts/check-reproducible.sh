#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Verifies reproducible builds (C5.L3): builds the release source archive
# and the static library libpain001_sdk.a twice in separate build
# directories under a fixed SOURCE_DATE_EPOCH with path remapping and
# deterministic archive timestamps, and fails if any SHA-256 differs.
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
repo_root="$PWD"

export SOURCE_DATE_EPOCH="${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct HEAD)}"
export ZERO_AR_DATE=1
export TZ=UTC
export LC_ALL=C

sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "$1" | awk '{print $1}'
  else
    shasum -a 256 "$1" | awk '{print $1}'
  fi
}

json_src=""
for candidate in build build-coverage build-bench; do
  if [ -d "$candidate/_deps/nlohmann_json-src" ]; then
    json_src="$(cd "$candidate/_deps/nlohmann_json-src" && pwd)"
    break
  fi
done

version="$(sed -n 's/^project(pain001_sdk VERSION \([0-9.]*\) .*/\1/p' CMakeLists.txt)"
work="$(mktemp -d "${TMPDIR:-/tmp}/pain001-cpp-repro.XXXXXX")"
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/a" "$work/b"

git archive --format=tar.gz --prefix="pain001-sdk-cpp-${version}/" -o "$work/a/src.tar.gz" HEAD
git archive --format=tar.gz --prefix="pain001-sdk-cpp-${version}/" -o "$work/b/src.tar.gz" HEAD

for slot in a b; do
  bdir="$work/build-$slot"
  extra_args=()
  if [ -n "$json_src" ]; then
    extra_args+=("-DFETCHCONTENT_SOURCE_DIR_NLOHMANN_JSON=${json_src}")
  fi
  cxx_flags="-ffile-prefix-map=${repo_root}=/src -ffile-prefix-map=${bdir}=/build"
  cmake -S . -B "$bdir" \
    -DCMAKE_BUILD_TYPE=Release \
    -DPAIN001_SDK_BUILD_TESTS=OFF \
    -DPAIN001_SDK_BUILD_EXAMPLES=OFF \
    -DPAIN001_SDK_INSTALL=OFF \
    "-DCMAKE_CXX_FLAGS=${cxx_flags}" \
    "${extra_args[@]}" >/dev/null
  cmake --build "$bdir" --target pain001_sdk --parallel >/dev/null
done

src_a="$(sha256_of "$work/a/src.tar.gz")"
src_b="$(sha256_of "$work/b/src.tar.gz")"
lib_a="$(sha256_of "$work/build-a/libpain001_sdk.a")"
lib_b="$(sha256_of "$work/build-b/libpain001_sdk.a")"

[ "$src_a" = "$src_b" ] || { echo "reproducible: source archive hash mismatch ($src_a vs $src_b)" >&2; exit 1; }
[ "$lib_a" = "$lib_b" ] || { echo "reproducible: libpain001_sdk.a hash mismatch ($lib_a vs $lib_b)" >&2; exit 1; }

echo "reproducible: identical SHA-256 across two builds (SOURCE_DATE_EPOCH=$SOURCE_DATE_EPOCH)"
echo "  archive: $src_a"
echo "  library: $lib_a"
