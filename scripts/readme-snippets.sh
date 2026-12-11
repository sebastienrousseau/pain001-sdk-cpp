#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Extracts every ```cpp block of README.md and compiles each as a
# standalone CMake consumer against the SDK. When PAIN001_BASE_URL is set
# (and --compile-only is not passed), it also runs each compiled snippet
# against the live server.
#
# Usage: scripts/readme-snippets.sh [--compile-only] [build-dir]
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")/.."
repo_root="$PWD"

compile_only=0
if [ "${1:-}" = "--compile-only" ]; then
  compile_only=1
  shift
fi

json_src=""
for candidate in "${1:-build}" build build-coverage build-bench; do
  if [ -d "$candidate/_deps/nlohmann_json-src" ]; then
    json_src="$(cd "$candidate/_deps/nlohmann_json-src" && pwd)"
    break
  fi
done

work="$(mktemp -d "${TMPDIR:-/tmp}/pain001-cpp-readme.XXXXXX")"
trap 'rm -rf "$work"' EXIT

awk -v dir="$work" '
  /^```cpp$/ { n++; file = sprintf("%s/snippet_%02d.cpp", dir, n); inside = 1; next }
  /^```$/ && inside { inside = 0; close(file); next }
  inside { print > file }
' README.md

count=0
for src in "$work"/snippet_*.cpp; do
  [ -e "$src" ] || { echo "readme-snippets: no cpp blocks in README.md" >&2; exit 1; }
  name="$(basename "$src" .cpp)"
  cat > "$work/CMakeLists.txt" <<CMAKE
cmake_minimum_required(VERSION 3.20)
project(readme_snippet LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
add_subdirectory("${repo_root}" sdk EXCLUDE_FROM_ALL)
add_executable(snippet "${src}")
target_link_libraries(snippet PRIVATE pain001::sdk)
CMAKE
  rm -rf "$work/build"
  extra_args=()
  if [ -n "$json_src" ]; then
    extra_args+=("-DFETCHCONTENT_SOURCE_DIR_NLOHMANN_JSON=${json_src}")
  fi
  cmake -S "$work" -B "$work/build" \
    -DPAIN001_SDK_BUILD_TESTS=OFF \
    -DPAIN001_SDK_BUILD_EXAMPLES=OFF \
    -DPAIN001_SDK_INSTALL=OFF \
    "${extra_args[@]}" > "$work/$name.log"
  cmake --build "$work/build" --parallel >> "$work/$name.log" 2>&1 || {
    cat "$work/$name.log" >&2
    echo "readme-snippets: FAIL $name failed to compile" >&2
    exit 1
  }
  if [ "$compile_only" -eq 0 ] && [ -n "${PAIN001_BASE_URL:-}" ] && [ -z "${PAIN001_API_KEY:-}" ]; then
    "$work/build/snippet" > "$work/$name.out" 2>&1
  fi
  count=$((count + 1))
done

echo "readme-snippets: $count C++ block(s) compiled cleanly"
