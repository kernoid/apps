#!/bin/sh
# SPDX-License-Identifier: MIT
# Puts the app on the kit of a release of kernoid, once kernoid/kernoid has its tag: scripts/kit-release.sh X.Y.Z
# It moves pubspec_overrides.yaml (scripts/kit.sh) aside, names the tag in pubspec.yaml, makes pubspec.lock and – on a
# Mac with CocoaPods – both Podfile.lock from it, and checks the result (scripts/release-check.sh). It commits nothing.
set -eu
cd "$(dirname "$0")/.."
version=${1:-}
case "$version" in
  [0-9]*.[0-9]*.[0-9]*) ;;
  *) echo "usage: scripts/kit-release.sh X.Y.Z" >&2; exit 2 ;;
esac
kernoid=https://github.com/kernoid/kernoid
have=$(sed -n 's/^version: \([^+[:space:]]*\).*/\1/p' pubspec.yaml)
[ "$have" = "$version" ] || { echo "pubspec.yaml has the version $have: set it to $version first" >&2; exit 1; }
# Before anything is changed.
git ls-remote --exit-code --tags "$kernoid" "refs/tags/v$version" >/dev/null \
  || { echo "$kernoid has no tag v$version yet (or is not reached)" >&2; exit 1; }

if [ -e pubspec_overrides.yaml ]; then
  aside=pubspec_overrides.yaml.aside-$(date +%Y%m%d-%H%M%S)
  mv pubspec_overrides.yaml "$aside"
  echo "moved aside: $aside"
fi

# The refs of the kit's packages alone; written beside and moved, as sed -i differs between systems.
awk -v ref="v$version" '
  /^  [a-z_0-9]+:/ { kit = $1 ~ /^kernoid_/ }
  kit && /^      ref: / { print "      ref: " ref; next }
  { print }' pubspec.yaml >pubspec.yaml.new
mv pubspec.yaml.new pubspec.yaml
flutter pub get
# As the release builds with it.
flutter pub get --enforce-lockfile

# Other packages that came or changed: they are to be exact and at least 14 days old (CLAUDE.md, Rules).
versions() { awk '/^  [a-z_0-9]+:/ { name = $1 } /^    version: / { if (name !~ /^kernoid_/) print name, $2 }' | sort; }
before=$(mktemp)
after=$(mktemp)
git show HEAD:pubspec.lock | versions >"$before"
versions <pubspec.lock >"$after"
if ! diff "$before" "$after" >/dev/null; then
  echo "other packages changed – check their age (CLAUDE.md, Rules):"
  diff "$before" "$after" | grep '^[<>]' || true
fi
rm "$before" "$after"

if [ "$(uname)" = Darwin ] && command -v pod >/dev/null 2>&1; then
  flutter build macos --config-only
  flutter build ios --config-only --no-codesign
else
  echo "no CocoaPods here: on a Mac run 'flutter build macos --config-only' and 'flutter build ios --config-only --no-codesign'," \
    "which bring macos/Podfile.lock and ios/Podfile.lock up to date"
fi

echo
git status --short
scripts/release-check.sh "$version"
