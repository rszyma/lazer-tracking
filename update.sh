#!/usr/bin/env -S nix shell nixpkgs#curl nixpkgs#jq -c bash
# Updates info.json to the newest osu! release of each stream.
# Adapted from https://github.com/fufexan/nix-gaming (MIT, Copyright (c) 2021 Mihai Fufezan).
set -eu

cd "$(dirname "$0")"
info=info.json

auth=()
if [ -n "${GITHUB_TOKEN:-}" ]; then
  auth=(-H "Authorization: Bearer $GITHUB_TOKEN")
fi
releases="$(curl -fsSL "${auth[@]}" "https://api.github.com/repos/ppy/osu/releases")"

for stream in $(jq -r 'keys[]' "$info"); do
  query=$(jq -r ".$stream.query" "$info")
  # Sort by creation date in case the GitHub release order is wrong.
  version=$(jq -r "sort_by(.created_at) | reverse | $query" <<<"$releases")
  oldversion=$(jq -r ".$stream.version" "$info")

  if [ "$version" = "$oldversion" ]; then
    echo "$stream: up to date ($version)"
    continue
  fi

  url="https://github.com/ppy/osu/releases/download/$version/osu.AppImage"
  if ! hash=$(nix store prefetch-file --json "$url" | jq -r .hash); then
    echo "$stream: $version has no AppImage (yet), skipping"
    continue
  fi

  jq --arg s "$stream" --arg v "$version" --arg h "$hash" \
    '.[$s].version = $v | .[$s].hash = $h' "$info" >"$info.tmp"
  mv "$info.tmp" "$info"
  echo "$stream: $oldversion -> $version"
done
