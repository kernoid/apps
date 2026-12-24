#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The macOS app of a release, as an archive: scripts/release-macos.sh <file.zip>
#
# Rust and Dart write the paths of source files into a program. Releases may be built on the project's own Mac, whose
# home directory names a person: Rust gets another name for it, and the app is built in a copy of this checkout outside
# of it, with the packages beside it – Swift names the files of the plugins. The archive is refused if a path is left.
set -euo pipefail

cd "$(dirname "$0")/.."
mkdir -p "$(dirname "$1")"
archive="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
work=$(mktemp -d /private/tmp/kernoid-app.XXXXXX)
trap 'rm -rf "$work"' EXIT
mkdir "$work/app"
git archive HEAD | tar -x -C "$work/app"
cd "$work/app"

export PUB_CACHE="$work/pub"
export RUSTFLAGS="${RUSTFLAGS:-} --remap-path-prefix=$HOME=/home"
export CFLAGS="${CFLAGS:-} -ffile-prefix-map=$HOME=/home"
flutter=${FLUTTER:-flutter}
"$flutter" pub get --enforce-lockfile
"$flutter" build macos --release
app=build/macos/Build/Products/Release/kernoid.app
if left=$(grep -rlaF "$HOME/" "$app"); then
  echo "::error::these files name the home directory: $left"
  while read -r file; do strings -a "$file" | grep -F "$HOME/" | sort -u | head -5; done <<<"$left"
  exit 1
fi
# Without the attributes macOS gives to files on a Mac in use: `unzip` makes files of them, which break the signature.
ditto -c -k --norsrc --noextattr --keepParent "$app" "$archive"
