#!/usr/bin/env bash
# Prints the next release version and the tag of the latest release, as GitHub output lines.
# A version argument replaces the calculated one, for example to reset a bad release. Otherwise the
# latest release is bumped by the commit titles since it: [major] or [minor] bumps that part, anything
# else the patch.
set -euo pipefail

latest="$(gh release view --json tagName --jq .tagName)"
version="${1:-}"
if [[ -z "$version" ]]; then
  titles="$(git log --format=%s "${latest}..HEAD")"
  IFS=. read -r major minor patch <<< "${latest#v}"
  if grep -qF '[major]' <<< "$titles"; then
    version="$((major + 1)).0.0"
  elif grep -qF '[minor]' <<< "$titles"; then
    version="${major}.$((minor + 1)).0"
  else
    version="${major}.${minor}.$((patch + 1))"
  fi
fi
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "Version must look like 1.2.3, got: $version" >&2
  exit 1
fi
echo "version=$version"
echo "previous=$latest"
