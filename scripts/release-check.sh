#!/bin/sh
# SPDX-License-Identifier: MIT
# Whether the app can be released as it is: pubspec.yaml takes every package of the kit from one tag of kernoid's, of the
# app's own major and minor version – the apps 0.12.1 may stand on kernoid 0.12.0 –, pubspec.lock was made from it, and the changelog has the version with its date. Run without arguments, or
# with the version the tag names; `--warn` says the same and succeeds – for CI, as between preparing a release and
# kernoid's tag nothing else is possible. What it finds missing is done by scripts/kit-release.sh.
set -eu
cd "$(dirname "$0")/.."
level=error
if [ "${1:-}" = --warn ]; then level=warning; shift; fi
version=$(sed -n 's/^version: \([^+[:space:]]*\).*/\1/p' pubspec.yaml)
failed=0
problem() {
  failed=1
  # As an annotation of the run in GitHub Actions.
  if [ -n "${GITHUB_ACTIONS:-}" ]; then echo "::$level::$1"; else echo "$level: $1" >&2; fi
}

[ -z "${1:-}" ] || [ "$1" = "$version" ] || problem "the tag names $1, pubspec.yaml $version"

# name, ref – of every package of the kit in pubspec.yaml; one without a ref is only named again (`any`).
wanted=$(awk '
  /^  [a-z_0-9]+:/ { name = $1; sub(":", "", name) }
  /^      ref: / && name ~ /^kernoid_/ { print name, $2 }' pubspec.yaml | sort -u)
[ -n "$wanted" ] || problem "pubspec.yaml names no package of the kit"
# The kit's version: that of the first package; the others are held to it below.
kit=$(echo "$wanted" | awk 'NR == 1 { sub("^v", "", $2); print $2 }')
[ "${kit%.*}" = "${version%.*}" ] || problem "the kit is of kernoid $kit, the app of ${version%.*}"
# name, source, ref – of every one in pubspec.lock.
locked=$(awk '
  function out() { if (name ~ /^kernoid_/) print name, source, ref }
  /^  [a-z_0-9]+:/ { out(); name = $1; sub(":", "", name); source = "-"; ref = "-" }
  /^[a-z]/ { out(); name = "" }
  /^    source: / { source = $2 }
  /^      ref: / { ref = $2; gsub("\"", "", ref) }
  END { out() }' pubspec.lock)

stale=
for name in $(echo "$wanted" | cut -d" " -f1 | uniq); do
  refs=$(echo "$wanted" | awk -v n="$name" '$1 == n { print $2 }' | xargs)
  [ "$refs" = "v$kit" ] || problem "pubspec.yaml takes $name from $refs, not v$kit"
  found=$(echo "$locked" | awk -v n="$name" '$1 == n { print $2, $3 }')
  [ "$found" = "git v$kit" ] || stale="$stale $name (${found:-missing})"
done
# What the lock has beyond that comes with the others, from the same tag.
for name in $(echo "$locked" | awk -v r="v$kit" '$2 != "git" || $3 != r { print $1 }'); do
  case " $stale " in *" $name ("*) ;; *) stale="$stale $name" ;; esac
done
[ -z "$stale" ] || problem "pubspec.lock is not of kernoid v$kit: run scripts/kit-release.sh $kit once kernoid has that tag. Not from it:$stale"

heading=$(grep -F "## [$version]" CHANGELOG.md || true)
case "$heading" in
  "## [$version] – "[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;;
  "") problem "CHANGELOG.md has no section [$version]" ;;
  *) problem "CHANGELOG.md has no date for [$version]: '$heading'" ;;
esac

if [ "$failed" = 0 ]; then echo "ready to release: $version, the kit of kernoid v$kit"; fi
[ "$failed" = 0 ] || [ "$level" = warning ]
