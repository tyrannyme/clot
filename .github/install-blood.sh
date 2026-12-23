#!/bin/sh
# Installs the Blood compiler that clot is built with, through Blood's own installer. The installer checks the
# toolchain against the release's checksums; this checks the installer.
set -eu

version=0.0.20
installer_sha256=2e2c0e901fda87443130bc45e69678974c581a466e645b441b3dc0d0dfe44ab8

dir="$(mktemp -d)"
curl -fsSL --retry 3 -o "$dir/install.sh" "https://github.com/anomalyco/blood/raw/v$version/tools/install/install.sh"
echo "$installer_sha256  $dir/install.sh" | shasum -a 256 -c -
sh "$dir/install.sh" --version "$version"
if [ -n "${GITHUB_PATH:-}" ]; then echo "$HOME/.blood/bin" >> "$GITHUB_PATH"; fi
