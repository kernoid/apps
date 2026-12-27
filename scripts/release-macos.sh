#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# The macOS app of a release, as an archive: scripts/release-macos.sh <file.zip>
#
# Rust and Dart write the paths of source files into a program. Releases may be built on the project's own Mac, whose
# home directory names a person: the app is built in a copy of this checkout outside of it, with the packages and the
# crates beside it – Swift names the files of the plugins –, and Rust gets another name for it, through
# CARGO_ENCODED_RUSTFLAGS: Dart hands a build hook only variables of certain names, and RUSTFLAGS is none of them. Not
# with CFLAGS: OpenSSL writes those into the program. The archive is refused if the home directory or the account is left.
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
export CARGO_HOME="$work/cargo"
unset RUSTFLAGS
export CARGO_ENCODED_RUSTFLAGS="--remap-path-prefix=$HOME=/home"
unset CFLAGS CXXFLAGS
flutter=${FLUTTER:-flutter}
"$flutter" pub get --enforce-lockfile
"$flutter" build macos --release
app=build/macos/Build/Products/Release/kernoid.app
# The home directory, and the account by itself as a word; GitHub's is called `runner`, which says nothing and is in
# every Flutter app. What is found is not printed: the log is public.
if left=$(LC_ALL=C grep -rlaF "$HOME" "$app"); then
  echo "::error::these files name the home directory: $left" >&2
  exit 1
fi
account=$(id -un)
if [ "$account" != runner ] && left=$(LC_ALL=C grep -rlawF "$account" "$app"); then
  echo "::error::these files name the account: $left" >&2
  exit 1
fi
# Without the attributes macOS gives to files on a Mac in use: `unzip` makes files of them, which break the signature.
ditto -c -k --norsrc --noextattr --keepParent "$app" "$archive"
