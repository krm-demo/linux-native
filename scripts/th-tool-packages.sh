#!/usr/bin/env bash
# Builds the .deb and .rpm packages of th-tool for a release of krm-demo/core-utils, from its Linux archives:
#   scripts/th-tool-packages.sh 21.37.1 build/packages
# -> build/packages/th-tool_21.37.1-1_{amd64,arm64}.deb and th-tool-21.37.1-1.{x86_64,aarch64}.rpm
# Needs gh (GH_TOKEN) and nfpm. The .rpm files are signed when NFPM_RPM_KEY_FILE (an armored secret key) and
# NFPM_RPM_PASSPHRASE are set.
set -euo pipefail
VERSION=$1
OUT=$2
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$OUT"

gh release download "$VERSION" --repo krm-demo/core-utils --dir "$work" \
  --pattern "th-tool-$VERSION-checksums.txt" --pattern "th-tool-$VERSION-linux-*.tar.gz"
(cd "$work" && sha256sum --ignore-missing --strict -c "th-tool-$VERSION-checksums.txt")

for arch in amd64 arm64; do
  case $arch in amd64) target=linux-x64 ;; arm64) target=linux-arm64 ;; esac
  src="$work/th-tool-$VERSION-$target"
  tar -xzf "$src.tar.gz" -C "$work"
  signature=""
  if [ -n "${NFPM_RPM_KEY_FILE:-}" ]; then
    signature="  signature:
    key_file: $NFPM_RPM_KEY_FILE"
  fi
  cat > "$work/nfpm-$arch.yaml" <<YAML
name: th-tool
arch: $arch
platform: linux
version: $VERSION
release: 1
section: utils
priority: optional
maintainer: krm-demo <krm-demo@users.noreply.github.com>
vendor: krm-demo
homepage: https://github.com/krm-demo/core-utils/tree/main/th-tool
license: Apache-2.0
description: |-
  Renders Thymeleaf templates (Markdown, HTML, any text) with JSON and properties as variables.
  A native binary (GraalVM native-image) of io.github.krm-demo:th-tool:$VERSION from Maven Central.
contents:
  - src: $src/th-tool
    dst: /usr/bin/th-tool
    file_info:
      mode: 0755
  - src: $src/LICENSE
    dst: /usr/share/doc/th-tool/LICENSE
  - src: $src/NOTICE
    dst: /usr/share/doc/th-tool/NOTICE
overrides:
  deb:
    depends:
      - libc6 (>= 2.34)
  rpm:
    depends:
      - glibc >= 2.34
rpm:
  summary: Renders Thymeleaf templates with JSON and properties as variables
  group: Applications/Text
$signature
YAML
  nfpm package --config "$work/nfpm-$arch.yaml" --packager deb --target "$OUT/"
  nfpm package --config "$work/nfpm-$arch.yaml" --packager rpm --target "$OUT/"
done
ls -la "$OUT"
