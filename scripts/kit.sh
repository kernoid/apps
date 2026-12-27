#!/bin/sh
# SPDX-License-Identifier: MIT
# Builds the app against a checkout of kernoid/kernoid beside this one (or KERNOID_DIR) instead of the release in
# pubspec.yaml: writes pubspec_overrides.yaml – not tracked – with a path for every package of the kit that pubspec.yaml
# names, and the other overrides of pubspec.yaml, which such a file takes the place of. CI does the same with the checkout of KERNOID_REF. Remove the file to go back to the release (and never commit
# a pubspec.lock made with it).
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
kernoid=$(cd "${KERNOID_DIR:-$here/../kernoid}" && pwd)
kit="$kernoid/kit/flutter"
[ -d "$kit/kernoid_shell" ] || { echo "no kit at $kit" >&2; exit 1; }
# Git Bash on Windows names paths /d/…, which Dart cannot read: give it D:/… there.
if command -v cygpath >/dev/null 2>&1; then kit=$(cygpath -m "$kit"); fi
{
  echo "# Written by scripts/kit.sh – the kit of $kit, not the release."
  echo "dependency_overrides:"
  for package in "$kit"/kernoid_*; do
    name=$(basename "$package")
    # Only what the app is made of: an override brings its package into the build, asked for or not.
    grep -q "^  $name:" "$here/pubspec.yaml" || continue
    printf '  %s:\n    path: %s\n' "$name" "$package"
  done
  awk '/^[a-z]/ { on = $1 == "dependency_overrides:" } on && /^  [a-z_0-9]+: [^ ]/' "$here/pubspec.yaml"
} >"$here/pubspec_overrides.yaml"
echo "pubspec_overrides.yaml: the kit of $kit"
