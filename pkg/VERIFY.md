<!-- SPDX-License-Identifier: Apache-2.0 OR MIT -->

# Verifying a pain001-sdk-cpp release

Every release is built in GitHub Actions from an SSH-signed annotated tag
and carries the source archive, a CycloneDX SBOM, `SHA256SUMS`, and
SLSA Build Level 2 provenance attestations.

## 1. Verify the signed tag

```sh
git clone https://github.com/sebastienrousseau/pain001-sdk-cpp
cd pain001-sdk-cpp
git config gpg.ssh.allowedSignersFile KEYS.asc
git verify-tag v0.0.98
```

`KEYS.asc` is in OpenSSH `allowed-signers` format; its git history is the
trust log.

## 2. Verify the release archive and CycloneDX SBOM checksums

```sh
gh release download v0.0.98 --repo sebastienrousseau/pain001-sdk-cpp
sha256sum -c SHA256SUMS
```

## 3. Verify SLSA build provenance

```sh
gh attestation verify pain001-sdk-cpp-0.0.98.tar.gz \
  --repo sebastienrousseau/pain001-sdk-cpp
gh attestation verify pain001-sdk-cpp-0.0.98.cdx.json \
  --repo sebastienrousseau/pain001-sdk-cpp
```

## 4. Build and install from the verified archive

```sh
tar xzf pain001-sdk-cpp-0.0.98.tar.gz
cmake -S pain001-sdk-cpp-0.0.98 -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
cmake --install build --prefix /opt/pain001
```

## 5. Verify a commit

```sh
git config gpg.ssh.allowedSignersFile KEYS.asc
git verify-commit HEAD
```

Every commit also carries a `Signed-off-by` trailer (Developer
Certificate of Origin), enforced on pull requests by `dco.yml`.
