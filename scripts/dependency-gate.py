#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 OR MIT
"""Hold third-party dependencies to dependency-baseline.json (AGENTS.md section 11).

Counts five dependency surfaces:
- cmake:   FetchContent archives declared in CMakeLists.txt files
- pip:     packages locked in ci/server-requirements.txt and docs/requirements.txt
- actions: GitHub Actions referenced via `uses:` under .github/
- images:  container base images in Dockerfiles and .devcontainer/devcontainer.json
- tools:   tools installed by CI, Makefile or pre-commit
"""

from __future__ import annotations

import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
BASELINE = ROOT / "dependency-baseline.json"

PIN = re.compile(r"FetchContent_Declare\(\s*(\w+)\s+URL\s+(\S+)")
PIP_PKG = re.compile(r"^([A-Za-z0-9_.-]+)==[0-9A-Za-z_.-]+", re.M)
USES = re.compile(r"^\s*(?:-\s*)?uses:\s*([^@\s#]+)", re.M)
FROM = re.compile(r"^\s*FROM\s+(?:--\S+\s+)*([^\s@:]+)", re.M)
IMAGE = re.compile(r'"image"\s*:\s*"([^"@:]+)')
CARGO_INSTALL = re.compile(r"cargo\s+install\s+(?:--\S+\s+)*([A-Za-z0-9_-]+)")
NPX = re.compile(r"npx\s+(?:--yes\s+|-y\s+)?(@?[A-Za-z0-9_./-]+)")
HOOK_REPO = re.compile(r"^\s*-\s*repo:\s*(\S+)", re.M)


def read(path: pathlib.Path) -> str:
    return path.read_text(encoding="utf-8") if path.is_file() else ""


def unversioned(name: str) -> str:
    at = name.find("@", 1)
    return name[:at] if at > 0 else name


def cmake_packages() -> set[str]:
    found: set[str] = set()
    for rel in ("CMakeLists.txt", "tests/CMakeLists.txt", "benchmarks/CMakeLists.txt"):
        for name, _ in PIN.findall(read(ROOT / rel)):
            found.add(name)
    return found


def pip_packages() -> set[str]:
    found: set[str] = set()
    for rel in ("ci/server-requirements.txt", "docs/requirements.txt"):
        found.update(m.lower() for m in PIP_PKG.findall(read(ROOT / rel)))
    return found


def current() -> dict[str, set[str]]:
    ci_paths = sorted((ROOT / ".github").rglob("*.y*ml"))
    actions = {
        m
        for path in ci_paths
        for m in USES.findall(read(path))
        if not m.startswith("./")
    }
    images = set(IMAGE.findall(read(ROOT / ".devcontainer" / "devcontainer.json")))
    for dockerfile in ROOT.rglob("Dockerfile*"):
        if ".git" not in dockerfile.parts and not any(p.startswith("build") for p in dockerfile.parts):
            images.update(FROM.findall(read(dockerfile)))

    tools: set[str] = set()
    for path in ci_paths:
        text = read(path)
        tools.update(unversioned(m) for m in NPX.findall(text))
        tools.update(unversioned(m) for m in CARGO_INSTALL.findall(text))
    tools.update(HOOK_REPO.findall(read(ROOT / ".pre-commit-config.yaml")))
    if "osv-scanner" in "\n".join(read(p) for p in ci_paths):
        tools.add("osv-scanner")
    return {
        "cmake": cmake_packages(),
        "pip": pip_packages(),
        "actions": actions,
        "images": images,
        "tools": {t for t in tools if t},
    }


def main(argv: list[str]) -> int:
    now = current()
    if "--update" in argv:
        data = {k: sorted(v) for k, v in sorted(now.items())}
        BASELINE.write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8")
        print("dependency-gate: wrote dependency-baseline.json")
        return 0

    base = json.loads(read(BASELINE) or "{}")
    added = [
        f"{k}: {n}"
        for k in sorted(now)
        for n in sorted(now[k] - set(base.get(k, [])))
    ]
    if added:
        for item in added:
            print(f"dependency-gate: unapproved addition -> {item}", file=sys.stderr)
        return 1
    shrunk = sum(len(set(base.get(k, [])) - now[k]) for k in now)
    counts = ", ".join(f"{k}={len(v)}" for k, v in sorted(now.items()))
    note = f" ({shrunk} fewer than baseline; run --update)" if shrunk else ""
    print(f"dependency-gate: within baseline ({counts}){note}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
