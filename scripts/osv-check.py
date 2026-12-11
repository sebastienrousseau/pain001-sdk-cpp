#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Fail when OSV lists a known vulnerability in a pinned CMake dependency.

nlohmann/json, GoogleTest and Google Benchmark are FetchContent archives
pinned by URL and SHA-256 in CMakeLists.txt, tests/CMakeLists.txt and
benchmarks/CMakeLists.txt (read via scripts/sbom.py). OSV indexes C and
C++ repositories under the GIT ecosystem by git URL and tag; a canary
query against a historical curl tag with published CVEs proves the API is
answering non-empty results before scanning our pins.
"""

from __future__ import annotations

import json
import sys
import urllib.request

import sbom

OSV_QUERY = "https://api.osv.dev/v1/query"
CANARY = ("curl/curl", "curl-8_5_0")


def known_vulnerabilities(repository: str, tag: str) -> list[str]:
    query = {
        "package": {
            "name": f"https://github.com/{repository}.git",
            "ecosystem": "GIT",
        },
        "version": tag,
    }
    request = urllib.request.Request(
        OSV_QUERY,
        data=json.dumps(query).encode("utf-8"),
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(request, timeout=30) as response:
        answer = json.load(response)
    return sorted(vuln["id"] for vuln in answer.get("vulns", []))


def main() -> int:
    if not known_vulnerabilities(*CANARY):
        print(f"osv-check: canary {CANARY} returned nothing; OSV API check failed", file=sys.stderr)
        return 1
    status = 0
    for component in sbom.pinned_components():
        repository = component["purl"].split("pkg:github/")[1].split("@")[0]
        tag = "v" + component["version"]
        found = known_vulnerabilities(repository, tag)
        verdict = ", ".join(found) if found else "no known vulnerabilities"
        print(f"{repository} {tag}: {verdict}")
        if found:
            status = 1
    return status


if __name__ == "__main__":
    raise SystemExit(main())
