#!/usr/bin/env bash
set -euo pipefail

if [[ ! -f .gitmodules ]]; then
  echo "Run this script from the Irisgram repository root."
  exit 1
fi
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "This folder is not a Git repository. Initialize/clone your GitHub repository first."
  exit 1
fi

tmp="$(mktemp)"
cp .gitmodules "$tmp"
# The source ZIP carries the URLs but not the original gitlink entries.
# Recreate each submodule entry as a real Git submodule.
while read -r key path; do
  section="${key%.path}"
  url="$(git config -f "$tmp" --get "${section}.url")"
  [[ -n "$path" && -n "$url" ]] || continue
  echo "Adding submodule: $path"
  git submodule add --force "$url" "$path"
done < <(git config -f "$tmp" --get-regexp '^submodule\..*\.path$' || true)
rm -f "$tmp"
echo "Submodules added. Review with 'git status', then commit and push."
