# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# `make check` is the gate: format, file size, build with warnings as
# errors, tests (the conformance kit and typed tests run when
# PAIN001_BASE_URL is set, and skip otherwise), and clang-tidy.
# A missing clang-format or clang-tidy is reported and skipped locally;
# CI always has both. The gate builds the fuzz targets with a replay main
# and runs their seed corpus, and builds the benchmarks without running
# them (`make bench` runs them); `make fuzz` runs the fuzz targets under libFuzzer
# (clang with the compiler-rt fuzzer runtime, not Apple clang).

CMAKE        ?= cmake
CTEST        ?= ctest
CLANG_FORMAT ?= clang-format
CLANG_TIDY   ?= clang-tidy
RCA          ?= rust-code-analysis-cli
BUILD_DIR    ?= build
BUILD_TYPE   ?= Debug
CMAKE_ARGS   ?=
FUZZ_ARGS    ?= -DPAIN001_SDK_BUILD_FUZZERS=ON -DPAIN001_SDK_FUZZ_ENGINE=standalone
FUZZ_DIR     ?= build-fuzz
FUZZ_SECONDS ?= 30
FUZZ_FLAGS   ?= -fsanitize=address,undefined -fno-sanitize-recover=undefined
FUZZ_TARGETS  = response error
COV_DIR      ?= build-coverage
PKG_DIR      ?= build-package
BENCH_DIR    ?= build-bench
BENCH_ARGS   ?=
DOXYGEN      ?= doxygen
MKDOCS       ?= mkdocs
OSV_SCANNER  ?= osv-scanner
COV_FLAGS     = -fprofile-instr-generate -fcoverage-mapping
LLVM_COV     ?= $(shell command -v llvm-cov 2>/dev/null || xcrun --find llvm-cov 2>/dev/null)
LLVM_PROFDATA ?= $(shell command -v llvm-profdata 2>/dev/null || xcrun --find llvm-profdata 2>/dev/null)

SOURCES = $(shell find include src tests examples fuzz benchmarks -type f \( -name '*.cpp' -o -name '*.hpp' \) | sort)
TIDY_SOURCES = $(shell find src tests examples fuzz benchmarks -type f -name '*.cpp' | sort)

.PHONY: check configure build test conformance examples bench regression docs demo fuzz format format-check filesize versions dependency-check readme-check reproducible sbom audit complexity coverage package-test tidy clean

check: versions dependency-check readme-check format-check filesize complexity build test tidy

configure:
	$(CMAKE) -S . -B $(BUILD_DIR) -DCMAKE_BUILD_TYPE=$(BUILD_TYPE) \
	  -DPAIN001_SDK_WERROR=ON -DCMAKE_EXPORT_COMPILE_COMMANDS=ON $(FUZZ_ARGS) \
	  -DPAIN001_SDK_BUILD_BENCHMARKS=ON $(CMAKE_ARGS)

build: configure
	$(CMAKE) --build $(BUILD_DIR) --parallel

test: build
	$(CTEST) --test-dir $(BUILD_DIR) --output-on-failure

# The kit and typed tests only, and fail (not skip) without a server.
conformance: build
	@test -n "$$PAIN001_BASE_URL" || { echo "set PAIN001_BASE_URL to a running pain001 serve"; exit 1; }
	@status=0; $(BUILD_DIR)/tests/pain001_sdk_tests --gtest_filter='Kit/Conformance.*:Live.*' \
	  > $(BUILD_DIR)/conformance.log 2>&1 || status=$$?; \
	cat $(BUILD_DIR)/conformance.log; \
	test "$$status" -eq 0 && ! grep -q '\[  SKIPPED \]' $(BUILD_DIR)/conformance.log

# Every example against the server at PAIN001_BASE_URL, which must have
# been started with PAIN001_API_KEY (scripts/run-examples.sh).
examples: build
	./scripts/run-examples.sh $(BUILD_DIR)

# Google Benchmark, Release build: the client's own cost per method (no
# network), then a loopback round trip per method to PAIN001_BASE_URL
# (skipped with a message when unset). CI passes a short BENCH_ARGS to
# smoke-run them; nothing is asserted.
bench:
	$(CMAKE) -S . -B $(BENCH_DIR) -DCMAKE_BUILD_TYPE=Release -DPAIN001_SDK_BUILD_TESTS=OFF \
	  -DPAIN001_SDK_BUILD_EXAMPLES=OFF -DPAIN001_SDK_BUILD_BENCHMARKS=ON $(CMAKE_ARGS)
	$(CMAKE) --build $(BENCH_DIR) --parallel
	$(BENCH_DIR)/benchmarks/pain001_bench_client $(BENCH_ARGS)
	$(BENCH_DIR)/benchmarks/pain001_bench_loopback $(BENCH_ARGS)

# Everything against a real server, which it installs (pinned), starts
# on a free loopback port and stops (scripts/regression.sh).
regression:
	./scripts/regression.sh

# The manual: Doxygen renders the header into docs/api/ (warnings fail),
# then MkDocs builds site/ strictly. Install MkDocs with
# `pip install --require-hashes -r docs/requirements.txt`.
docs:
	rm -rf docs/api
	$(DOXYGEN) Doxyfile
	$(MKDOCS) build --strict
	./scripts/check-site-footer.sh site

# libFuzzer with ASan and UBSan, FUZZ_SECONDS per target. New inputs go
# to $(FUZZ_DIR)/corpus, crash reproducers to $(FUZZ_DIR)/artifacts.
fuzz:
	$(CMAKE) -S . -B $(FUZZ_DIR) -DCMAKE_BUILD_TYPE=RelWithDebInfo -DPAIN001_SDK_WERROR=ON \
	  -DPAIN001_SDK_BUILD_TESTS=OFF -DPAIN001_SDK_BUILD_EXAMPLES=OFF \
	  -DPAIN001_SDK_BUILD_FUZZERS=ON -DPAIN001_SDK_FUZZ_ENGINE=libfuzzer \
	  "-DCMAKE_CXX_FLAGS=$(FUZZ_FLAGS)" "-DCMAKE_EXE_LINKER_FLAGS=$(FUZZ_FLAGS)"
	$(CMAKE) --build $(FUZZ_DIR) --parallel
	@mkdir -p $(FUZZ_DIR)/artifacts
	@for target in $(FUZZ_TARGETS); do \
	  mkdir -p $(FUZZ_DIR)/corpus/$$target; \
	  echo "== pain001_fuzz_$$target for $(FUZZ_SECONDS)s"; \
	  $(FUZZ_DIR)/fuzz/pain001_fuzz_$$target -max_total_time=$(FUZZ_SECONDS) \
	    -dict=fuzz/json.dict -artifact_prefix=$(FUZZ_DIR)/artifacts/$$target- \
	    -print_final_stats=1 $(FUZZ_DIR)/corpus/$$target fuzz/corpus/$$target || exit 1; \
	done

# Render .github/demo.gif with vhs. The tape starts the pain001 server
# from PAIN001_SERVER (default: `pain001` on PATH) on 127.0.0.1:18088 and
# runs the example against it; see CONTRIBUTING.md for the install.
PAIN001_SERVER ?= $(shell command -v pain001 2>/dev/null)
VHS            ?= vhs

demo:
	@test -n "$(PAIN001_SERVER)" && test -x "$(PAIN001_SERVER)" || { \
	  echo "demo: no pain001 server; set PAIN001_SERVER to a pain001 binary (see CONTRIBUTING.md)"; exit 1; }
	@command -v $(VHS) >/dev/null 2>&1 || { echo "demo: $(VHS) not found (https://github.com/charmbracelet/vhs)"; exit 1; }
	@! curl -s -o /dev/null http://127.0.0.1:18088/ || { echo "demo: 127.0.0.1:18088 is already in use"; exit 1; }
	$(CMAKE) -S . -B build-demo -DCMAKE_BUILD_TYPE=Release -DPAIN001_SDK_BUILD_TESTS=OFF
	$(CMAKE) --build build-demo --target pain001_basic --parallel
	PAIN001_SERVER="$(abspath $(PAIN001_SERVER))" $(VHS) .github/demo.tape

# Source-based coverage (clang for CC and CXX: GoogleTest enables C, and
# the link flags are clang's) of include/ and src/ from the unit tests
# alone, no server: fails below 100% line and branch. Exclusions are
# inline LCOV_EXCL markers with a reason (scripts/coverage-gate.py).
coverage:
	$(CMAKE) -S . -B $(COV_DIR) -DCMAKE_BUILD_TYPE=Debug -DPAIN001_SDK_WERROR=ON \
	  -DPAIN001_SDK_BUILD_EXAMPLES=OFF "-DCMAKE_CXX_FLAGS=$(COV_FLAGS)" \
	  "-DCMAKE_EXE_LINKER_FLAGS=$(COV_FLAGS)" $(CMAKE_ARGS)
	$(CMAKE) --build $(COV_DIR) --parallel
	rm -f $(COV_DIR)/*.profraw
	env -u PAIN001_BASE_URL LLVM_PROFILE_FILE=$(abspath $(COV_DIR))/cov-%p.profraw \
	  $(CTEST) --test-dir $(COV_DIR) --output-on-failure
	$(LLVM_PROFDATA) merge -sparse $(COV_DIR)/*.profraw -o $(COV_DIR)/coverage.profdata
	$(LLVM_COV) report $(COV_DIR)/tests/pain001_sdk_tests -instr-profile=$(COV_DIR)/coverage.profdata \
	  -ignore-filename-regex='/(_deps|tests|fuzz|examples|benchmarks)/' -show-branch-summary
	$(LLVM_COV) export $(COV_DIR)/tests/pain001_sdk_tests -instr-profile=$(COV_DIR)/coverage.profdata \
	  -ignore-filename-regex='/(_deps|tests|fuzz|examples|benchmarks)/' -format=lcov \
	  > $(COV_DIR)/coverage.lcov
	$(LLVM_COV) export $(COV_DIR)/tests/pain001_sdk_tests -instr-profile=$(COV_DIR)/coverage.profdata \
	  -ignore-filename-regex='/(_deps|tests|fuzz|examples|benchmarks)/' > $(COV_DIR)/coverage.json
	python3 scripts/coverage-gate.py $(COV_DIR)/coverage.lcov $(COV_DIR)/coverage.json

# Install into a staging prefix and build tests/package against it with
# find_package(pain001_sdk CONFIG): the installed package config works.
package-test:
	$(CMAKE) -S . -B $(PKG_DIR)/sdk -DCMAKE_BUILD_TYPE=Release -DPAIN001_SDK_BUILD_TESTS=OFF \
	  -DPAIN001_SDK_BUILD_EXAMPLES=OFF $(CMAKE_ARGS)
	$(CMAKE) --build $(PKG_DIR)/sdk --parallel
	rm -rf $(PKG_DIR)/prefix
	$(CMAKE) --install $(PKG_DIR)/sdk --prefix $(abspath $(PKG_DIR))/prefix
	$(CMAKE) -S tests/package -B $(PKG_DIR)/consumer -DCMAKE_BUILD_TYPE=Release \
	  -DCMAKE_PREFIX_PATH=$(abspath $(PKG_DIR))/prefix
	$(CMAKE) --build $(PKG_DIR)/consumer
	$(PKG_DIR)/consumer/consumer

format:
	$(CLANG_FORMAT) -i $(SOURCES)

format-check:
	@if command -v $(CLANG_FORMAT) >/dev/null 2>&1; then \
	  $(CLANG_FORMAT) --dry-run --Werror $(SOURCES); \
	else echo "$(CLANG_FORMAT) not found: format check skipped (CI runs it)"; fi

filesize:
	./scripts/check-file-size.sh

versions:
	./scripts/verify-release-versions

dependency-check:
	python3 -I scripts/dependency-gate.py

readme-check:
	./scripts/readme-check.sh

reproducible:
	./scripts/check-reproducible.sh

sbom:
	@mkdir -p build-audit
	@ver="$$(sed -n 's/^project(pain001_sdk VERSION \([0-9.]*\) .*/\1/p' CMakeLists.txt)"; \
	python3 scripts/sbom.py "$$ver" > build-audit/bom.cdx.json

audit: sbom
	@mkdir -p build-audit
	@$(OSV_SCANNER) scan source -L ci/server-requirements.txt -L docs/requirements.txt > build-audit/osv.txt 2>&1; rc=$$?; \
	cat build-audit/osv.txt; \
	grep -Eq 'found [1-9][0-9]* packages' build-audit/osv.txt || { echo "audit: no packages scanned" >&2; exit 1; }; \
	test "$$rc" -eq 0
	python3 scripts/osv-check.py

# Cyclomatic 10, cognitive 15, Halstead difficulty 30, 60 lines per
# function (rust-code-analysis-cli 0.0.25; CI always has it).
complexity:
	@if command -v $(RCA) >/dev/null 2>&1; then \
	  python3 scripts/check-complexity.py --rca $(RCA); \
	else echo "$(RCA) not found: complexity check skipped (CI runs it)"; fi

tidy: configure
	@if command -v $(CLANG_TIDY) >/dev/null 2>&1; then \
	  $(CLANG_TIDY) -p $(BUILD_DIR) --quiet $(TIDY_SOURCES); \
	else echo "$(CLANG_TIDY) not found: clang-tidy skipped (CI runs it)"; fi

clean:
	rm -rf $(BUILD_DIR) $(FUZZ_DIR) $(COV_DIR) $(PKG_DIR) $(BENCH_DIR) build-demo build-api build-audit docs/api site
