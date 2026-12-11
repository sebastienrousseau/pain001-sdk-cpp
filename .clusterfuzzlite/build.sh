#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Builds the C++ libFuzzer targets in fuzz/ for ClusterFuzzLite
# (AGENTS.md section 6.1), linking OSS-Fuzz's $LIB_FUZZING_ENGINE and
# shipping each target's dictionary and committed seed corpus.
set -euo pipefail

cd "${SRC:?}/pain001-sdk-cpp"
: "${OUT:?}"

cmake -S . -B "$WORK/build-fuzz" \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo \
  -DPAIN001_SDK_BUILD_TESTS=OFF \
  -DPAIN001_SDK_BUILD_EXAMPLES=OFF \
  -DPAIN001_SDK_INSTALL=OFF \
  -DPAIN001_SDK_BUILD_FUZZERS=ON \
  -DPAIN001_SDK_FUZZ_ENGINE=ossfuzz \
  "-DCMAKE_CXX_FLAGS=${CXXFLAGS:-}"

cmake --build "$WORK/build-fuzz" --parallel

for name in response error; do
  target="pain001_fuzz_${name}"
  cp "$WORK/build-fuzz/fuzz/${target}" "${OUT}/${target}"
  cp fuzz/json.dict "${OUT}/${target}.dict"
  if [[ -d "fuzz/corpus/${name}" ]]; then
    (cd "fuzz/corpus/${name}" && zip -q "${OUT}/${target}_seed_corpus.zip" ./*)
  fi
done
