#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# Verifies every built HTML page in site/ (except Doxygen's crawl index)
# carries the author footer link (AGENTS.md section 7.1.2).
set -euo pipefail

dir="${1:-site}"
[ -d "$dir" ] || { echo "check-site-footer: $dir does not exist" >&2; exit 1; }

pages=0
missing=0
while IFS= read -r -d '' page; do
  pages=$((pages + 1))
  if ! grep -Fq 'rel="author">Sebastien Rousseau</a>' "$page"; then
    echo "check-site-footer: missing author link in $page" >&2
    missing=$((missing + 1))
  fi
done < <(find "$dir" -name '*.html' -not -name 'doxygen_crawl.html' -print0)

if [ "$pages" -eq 0 ]; then
  echo "check-site-footer: no HTML pages found under $dir" >&2
  exit 1
fi
if [ "$missing" -ne 0 ]; then
  exit 1
fi
echo "check-site-footer: all $pages HTML pages carry the author link"
