# SPDX-FileCopyrightText: 2026 Sebastien Rousseau <sebastienrousseau@users.noreply.github.com>
# SPDX-License-Identifier: Apache-2.0 OR MIT
#
# ClusterFuzzLite build image for C++ (AGENTS.md section 6.1), pinned by
# SHA-256 digest for OpenSSF Scorecard Pinned-Dependencies compliance.
FROM gcr.io/oss-fuzz-base/base-builder-rust@sha256:728df31ce4865904cf5a222e2744af838873cf4bb5f30d6931a5614788d25261

RUN apt-get update \
  && apt-get install -y --no-install-recommends libcurl4-openssl-dev \
  && rm -rf /var/lib/apt/lists/*

COPY . $SRC/pain001-sdk-cpp
WORKDIR $SRC/pain001-sdk-cpp
COPY .clusterfuzzlite/build.sh $SRC/
