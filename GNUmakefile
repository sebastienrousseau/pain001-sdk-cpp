# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# The Unix install contract (PREFIX / DESTDIR). GNU make reads this file
# before Makefile; `include Makefile` keeps every developer target
# (`make check`, `make test`, `make coverage`, ...) available.
#
# pain001-sdk-cpp is a C++17 library with no CLI executable, so there is
# no command-line binary, shell completions or manpage to generate or
# install. `make install` builds the library and installs `libpain001_sdk`,
# `include/pain001/client.hpp`, the CMake package config and licences
# under $(DESTDIR)$(PREFIX); `make uninstall` removes every installed
# file recorded in CMake's install_manifest.txt.

.DEFAULT_GOAL := check

include Makefile

PREFIX      ?= /usr/local
DESTDIR     ?=
INSTALL_DIR ?= $(PKG_DIR)/gnu-install

.PHONY: install uninstall install-smoke

install:
	$(CMAKE) -S . -B $(INSTALL_DIR) -DCMAKE_BUILD_TYPE=Release \
	  -DPAIN001_SDK_BUILD_TESTS=OFF -DPAIN001_SDK_BUILD_EXAMPLES=OFF $(CMAKE_ARGS)
	$(CMAKE) --build $(INSTALL_DIR) --parallel
	DESTDIR="$(DESTDIR)" $(CMAKE) --install $(INSTALL_DIR) --prefix "$(PREFIX)"

uninstall:
	@test -f "$(INSTALL_DIR)/install_manifest.txt" || { \
	  echo "uninstall: $(INSTALL_DIR)/install_manifest.txt missing; run make install first" >&2; exit 1; }
	@while IFS= read -r file || [ -n "$$file" ]; do \
	  rm -f "$(DESTDIR)$$file"; \
	done < "$(INSTALL_DIR)/install_manifest.txt"
	@find "$(DESTDIR)$(PREFIX)" -depth -type d -empty -delete 2>/dev/null || true

install-smoke:
	@set -e; stage="$$(mktemp -d)"; trap 'rm -rf "$$stage"' EXIT; \
	$(MAKE) --no-print-directory install DESTDIR="$$stage" PREFIX=/usr >/dev/null; \
	test -f "$$stage/usr/include/pain001/client.hpp" || { echo "install-smoke: missing client.hpp" >&2; exit 1; }; \
	found_cfg="$$(find "$$stage/usr" -name pain001_sdkConfig.cmake)"; \
	[ -n "$$found_cfg" ] || { echo "install-smoke: missing pain001_sdkConfig.cmake" >&2; exit 1; }; \
	$(MAKE) --no-print-directory uninstall DESTDIR="$$stage" PREFIX=/usr >/dev/null; \
	left="$$(find "$$stage" -type f)"; \
	[ -z "$$left" ] || { echo "install-smoke: uninstall left $$left" >&2; exit 1; }; \
	echo "install-smoke: install and uninstall are clean under DESTDIR"
