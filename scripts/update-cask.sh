#!/bin/bash
# Point Casks/clipcraft.rb at ClipCraft's latest release, after checking the release's
# SHA256SUMS.txt against its minisign signature. Writes changed=true|false and version=<v> to
# $GITHUB_OUTPUT when it is set. Needs gh (with GH_TOKEN), curl and minisign.
set -euo pipefail

CASK=Casks/clipcraft.rb
REPO=MurilloMaia/clipcraft
# The keys built into ClipCraft's updater (apps/clipcraft/src/update_install.rs, SIGNING_KEYS):
# the primary signs every release; the backup is kept offline.
KEYS=(
  RWTlIqYflUhIeXJzIueNuqtzL1Odg7dBr8bUr2tOoUQVoRlCfxebAilg
  RWQox30Q2F1lSkzWNQfbSnnGWaqg94y7F84rs9FcUaS9A/yeAxxniHTE
)

out() { [ -n "${GITHUB_OUTPUT:-}" ] && echo "$1" >>"$GITHUB_OUTPUT"; return 0; }

tag=$(gh api "repos/$REPO/releases/latest" --jq .tag_name)
version=${tag#v}
if ! [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "unexpected tag: $tag" >&2
  exit 1
fi
current=$(sed -n 's/^  version "\(.*\)"$/\1/p' "$CASK")
if [ "$version" = "$current" ]; then
  echo "The cask is already at $version."
  out changed=false
  exit 0
fi

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
base="https://github.com/$REPO/releases/download/$tag"
curl -fsSL --proto '=https' -o "$dir/SHA256SUMS.txt" "$base/SHA256SUMS.txt"
curl -fsSL --proto '=https' -o "$dir/SHA256SUMS.txt.minisig" "$base/SHA256SUMS.txt.minisig"

verified=false
for key in "${KEYS[@]}"; do
  if minisign -V -q -P "$key" -m "$dir/SHA256SUMS.txt" -x "$dir/SHA256SUMS.txt.minisig"; then
    verified=true
    break
  fi
done
if [ "$verified" != true ]; then
  echo "SHA256SUMS.txt of $tag is not signed by ClipCraft's keys" >&2
  exit 1
fi

dmg="ClipCraft_${version}_universal.dmg"
sha=$(awk -v f="$dmg" '$2 == f { print $1 }' "$dir/SHA256SUMS.txt")
if ! [[ $sha =~ ^[0-9a-f]{64}$ ]]; then
  echo "no checksum for $dmg in SHA256SUMS.txt" >&2
  exit 1
fi

sed -i.bak \
  -e "s/^  version \".*\"$/  version \"$version\"/" \
  -e "s/^  sha256 \".*\"$/  sha256 \"$sha\"/" \
  "$CASK"
rm -f "$CASK.bak"
echo "The cask now points at $version ($sha)."
out changed=true
out "version=$version"
