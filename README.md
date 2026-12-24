<!-- SPDX-License-Identifier: MIT -->
# kernoid apps

The **first-party apps** of [kernoid](https://kernoid.dev) – one sovereign core for mail, identity and files – licensed
under **MIT**.

> **Status: preview.** Builds for macOS, Windows, Linux and Android are published with every
> [release](https://github.com/kernoid/apps/releases) – [kernoid.org](https://kernoid.org/#apps) has the downloads and
> says how to open them. They are **not signed**: for testing, not for data that matters. For iOS there is nothing to
> install yet, as an iPhone or iPad takes signed apps only; whoever builds the app runs it in the simulator.
>
> The app has mail, calendars, contacts, tasks, files and notifications, end-to-end encryption included. What it can do
> and what is missing is in the [changelog](CHANGELOG.md), where it is going in [docs/plan.md](docs/plan.md).

## What they are

- **One Flutter app** for macOS, iOS, Linux, Android and Windows – the same functions on every one of them, with
  files in the system's file manager through a small native part per system.
- **Clients of open protocols only** – JMAP, WebDAV, CalDAV/CardDAV, OIDC – through kernoid's Rust SDK (MIT,
  `kernoid-client`, with its feature `sync`, from crates.io). They contain no code of the kernoid server, which stays
  AGPL-3.0-or-later like its terminal app.
- **End-to-end encryption without setting it up** – keys, finding and publishing them, encrypting – on
  `kernoid-crypt`'s OpenPGP (feature `openpgp`, KPR 0006 of kernoid).
- **MIT**, so that they can be distributed through app stores as well – on phones and on desktops. Anyone may write
  their own apps against the same protocols.

## Build

[Flutter](https://docs.flutter.dev/get-started/install) 3.50.0 and [rustup](https://rustup.rs). The app is put together
from **kernoid's app kit** – Flutter packages in [kernoid/kernoid](https://github.com/kernoid/kernoid)
(`kit/flutter/`, KPR 0008, 18): the frame, mail, calendars, tasks, contacts, files, the look, the strings and the Rust side
(`kernoid_bridge`, on kernoid's Rust SDK). `pubspec.yaml` takes them from the release of the same version; to build
against a checkout of kernoid/kernoid beside this one, run `scripts/kit.sh` (it writes a `pubspec_overrides.yaml`, not
tracked). Then `flutter run -d macos` (or `ios`, `linux`, `android`, `windows`); the first build compiles the Rust
side, later ones only what changed. Linux needs `libgtk-3-dev`, `libwebkit2gtk-4.1-dev` and
`libayatana-appindicator3-dev`.

| Path | Content |
|---|---|
| `lib/main.dart` | which features the app has – those its server offers are shown |
| `native/apple/` | the File Provider extension of macOS and iOS (Swift) – the stores in Finder and the Files app – on the core in the kit's bridge (`rust/src/provider.rs` there); its targets are `KernoidFileProvider` in `macos/` and `ios/`, which build the bridge's crate as a static library (`build-rust.sh`) |
| `android/`, `windows/` | the DocumentsProvider and the Explorer integration around the same core |
| `integration_test/` | the app against a real kernoid, see the file's head |

Checks, as CI runs them (the kit's packages and their Rust side are checked in kernoid/kernoid):

```sh
scripts/kit.sh            # with kernoid/kernoid beside this checkout
dart format --output=none --set-exit-if-changed lib integration_test && flutter analyze lib integration_test
```

## Licence

MIT – see [LICENSE](LICENSE). Documentation prose is CC BY 4.0; the app icons are copies from [kernoid/brand](https://github.com/kernoid/brand) under CC BY-ND 4.0.
Contributions are signed off (`git commit -s`, [DCO](https://developercertificate.org/)).
