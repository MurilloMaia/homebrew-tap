#!/bin/bash
# Set the cask's version and sha256: scripts/set-cask.sh <version> <sha256>. Refuses anything
# that isn't a plain x.y.z version and a 64-digit hex checksum.
set -euo pipefail

CASK=Casks/clipcraft.rb
version=${1:-}
sha=${2:-}
if ! [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "not a version: $version" >&2
  exit 1
fi
if ! [[ $sha =~ ^[0-9a-f]{64}$ ]]; then
  echo "not a SHA-256: $sha" >&2
  exit 1
fi
sed -i.bak \
  -e "s/^  version \".*\"$/  version \"$version\"/" \
  -e "s/^  sha256 \".*\"$/  sha256 \"$sha\"/" \
  "$CASK"
rm -f "$CASK.bak"
echo "The cask now points at $version ($sha)."
