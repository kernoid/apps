<!-- SPDX-License-Identifier: CC-BY-4.0 -->
# kernoid apps – plan

What the first-party apps of kernoid are, how they are built and in which order. The design of kernoid itself is in
the KPRs of [kernoid/kernoid](https://github.com/kernoid/kernoid/tree/main/kpr); the files and their sync protocol
in [KPR 0005](https://github.com/kernoid/kernoid/blob/main/kpr/0005-files.md). Statements marked **OPEN** are not
decided or not verified.

## 1. Place in kernoid

kernoid is split along one line – **open protocols** – with one shared client library on the permissive side:

| Part | Repository | Licence | Content |
|---|---|---|---|
| Server | `kernoid/kernoid` | AGPL-3.0-or-later | identity, mail, calendars, contacts, files; the web app |
| Terminal app | `kernoid/kernoid` | AGPL-3.0-or-later | `kernoid-tui`, on the Rust SDK |
| Rust SDK | `kernoid/kernoid`, Cargo workspaces of their own | **MIT** | `kernoid-client` (the protocols; its feature `sync`: files kept in step, `keystore`: the system's key store), `kernoid-crypt` (feature `openpgp`: end-to-end encryption, KPR 0006), `kernoid-spaces` (feature `vault`: vaults on spaces); in `kit/`, on crates.io |
| TypeScript SDK | `kernoid/kernoid` (`kit/ts`) | MIT | `@kernoid/sdk`, for apps by others and other login pages |
| Flutter SDK | `kernoid/kernoid` (`kit/flutter/kernoid_sdk`) | MIT | for Flutter apps by others, in Dart alone; this app does not use it |
| App kit | `kernoid/kernoid` (`kit/flutter`, KPR 0008, 18) | MIT | the pages, the look, the strings and the Rust side of this app as Flutter packages |
| **Apps** | `kernoid/apps` (this one) | **MIT** | one Flutter app for macOS, iOS, Linux, Android and Windows |

- The apps speak JMAP (mail, calendars, tasks, contacts, files with `FileNode`), WebDAV, CalDAV/CardDAV and OIDC – through
  the Rust SDK, which is written from the specifications and kernoid's KPRs (their text is CC BY 4.0).
- The SDK lives beside the server so that a protocol change lands in one commit with its server side and is tested
  against the real server in CI. It is a workspace of its own with its own lock file and a `deny.toml` that admits
  permissive licences only, and CI checks that it reaches no server crate. It moves to a repository of its own only if
  kernoid's extensions become a specification of their own.
- The apps contain **no server code**. They take the app kit from `kernoid/kernoid` at the tag of the same version, and
  with it the SDK.
- Being MIT, the apps can be distributed through **app stores** – on phones and on desktops – which the AGPL is widely
  held not to allow (**OPEN**: review by someone who knows licence law, as for spezado). The terminal app stays
  AGPL; it does not go into stores.
- Their dependencies are **permissive** as well: `cargo deny` for Rust, a licence check of `pubspec.lock` for Dart
  (**OPEN**: tool). Exceptions are recorded with their reason (section 7: dbus on Linux, MPL-2.0).

## 2. Platforms and order

The versions and architectures built for are falkOSS's (starter pack, `docs/practices.md`, Platforms): macOS 27 and
later on Apple silicon (no Intel build), iOS and iPadOS 27 and later, Android 13 (API 33) and later on `arm64-v8a`,
Windows 11 and later on x64, Linux on x64 and arm64; x64 for Android and Arm64 for Windows once the community asks.
The Rust toolchain lists only these targets.

All five platforms are built **from the start and at the same time** – one code base, one CI matrix. Where work has to
be ordered (native parts, polish, store release), the priority is:

1. **macOS**
2. **iOS**
3. **Linux**
4. **Android**
5. **Windows**

**Feature parity:** the mobile apps can do everything the desktop apps can – mail, calendars, tasks, contacts, files with
sharing, links and versions, and the user's own account settings. The layout adapts to the screen; the functions do
not differ.

**No administration:** managing tenants, instances, domains, accounts of others, modules or policies stays in the
web app and the terminal app. The apps carry the user's own account settings only – profile, sign-in methods, app
passwords, devices, language, vacation response – and nothing with an effect beyond that account.

## 3. When

The first stable version of the app comes with kernoid's, 1.0 (maintainer, 2026-10-30): once falkOSS is incorporated and
holds the app stores' developer accounts – publishing in the stores needs that legal entity. Until then every release is
a preview with unsigned builds. In place are the Rust SDK, the features of the app with end-to-end encryption (section
6) and the parts of the system integration (section 5), as far as they run without a signature. Next come the open
points of this plan, in the order of section 2.

## 4. Layout

```
apps/
├── lib/main.dart        which features the app has
├── native/apple/        the File Provider extension (Swift), shared by macOS and iOS
├── macos/, ios/         Flutter runners; the `KernoidFileProvider` extension target
├── android/             Flutter runner; the DocumentsProvider in Kotlin
├── windows/, linux/     Flutter runners
├── integration_test/    the app against a real kernoid
├── scripts/             the kit of a checkout, or of a release
└── docs/                this plan

kernoid/kernoid, kit/flutter/
├── kernoid_shell/       the frame: login, navigation, account, notifications
├── kernoid_mail/, kernoid_calendar/, kernoid_contacts/, kernoid_tasks/, kernoid_files/
├── kernoid_ui/, kernoid_l10n/   the look; the strings (en, de)
├── kernoid_bridge/      the Rust side: `rust/src/api/`, what Dart sees, generated with flutter_rust_bridge;
│                        `rust/src/provider.rs`, the core of the file shells (section 5), with `provider/`: JNI for
│                        Android and the Cloud Files shell for Windows
└── kernoid_native/      builds that crate for every platform (cargokit, with the exact Rust it names)
```

`unsafe_code` only where foreign functions are called: the C boundary, JNI and the calls to Windows.

What the app can do is in the [changelog](../CHANGELOG.md). **OPEN**, besides sections 5 and 6:

- writing HTML mail;
- files attached to events and tasks, and the pictures of contacts;
- notifications and reminders of tasks while the app is closed, which need a push of the system (KPR 0019, 8 to 12);
- notices sealed for a program (KPR 0019).

## 5. Files in the operating system

What makes a sync client more than a folder is the **integration into the operating system**: files appear before they
are downloaded, open on demand and can be freed again. Every system offers this differently, and on Apple's systems
outside the app's own process – where no Flutter engine runs. These parts are therefore native, but thin: everything
that decides – what changed, what to download, what conflicts – is in the SDK's `sync` (`kernoid_client::sync`).

| Priority | System | Interface | Runs in | Shell |
|---|---|---|---|---|
| 1 | macOS 11+ | File Provider, `NSFileProviderReplicatedExtension` | an app extension, started by the system | Swift (`native/apple/`) |
| 2 | iOS/iPadOS 16+ | File Provider, the same API | an app extension with a tight memory limit | Swift (`native/apple/`) |
| 3 | Linux | no common interface | a folder kept in step in the background; placeholders through FUSE (**OPEN**, and whether Flatpak allows it) | Rust |
| 4 | Android | `DocumentsProvider` (Storage Access Framework) | the app's process, started by the system without the UI | Kotlin |
| 5 | Windows 10 1709+ | Cloud Files API (`cfapi`): sync root, placeholders, hydration callbacks | a small provider started at login | Rust |

```
                 Flutter UI (Dart)                        the system's file manager
                        │                                           │
               flutter_rust_bridge           File Provider (Swift) · DocumentsProvider (Kotlin) · cfapi · Linux
                        │                                           │
                        └──────────── kernoid_bridge ───────────────┘
                                           │
             kernoid-client (+ sync) · kernoid-crypt (openpgp) · kernoid-spaces (vault)   (MIT)
                                           │
                                     JMAP over HTTPS ── kernoid
```

The SDK's `sync` builds on what kernoid offers (KPR 0005):

- **Changes:** `FileNode/changes` from a state; when the state is too old (`cannotCalculateChanges`), a full
  `FileNode/query` and comparison. Push (EventSource or WebSocket) only says *that* something changed.
- **Transfers:** uploads and downloads in pieces (`Blob/upload` and ranges, RFC 9404), resumed after an interruption.
- **Conflicts:** a local change based on an older state than the server's is kept as a copy beside the server's
  version – never merged, never lost. The versions on the server help to recover.
- **Stores:** own files, drives and files shared with the user are roots of their own; rights (`mayRead`,
  `mayWrite`, …) decide what the shell offers.
- **Local state:** SQLite with the server's id, `blobId` and state per node and the journal state per store.

Where the shells stand – paths in `rust/` are those of the kit's `kernoid_bridge`:

- **Swift/Kotlin ↔ Rust:** a C boundary by hand (section 7). The core of the shells is `rust/src/provider.rs`: JSON messages through two C functions (`kernoid_provider_call`,
  `kernoid_provider_free`) for Swift, JNI for Kotlin, a plain call for Rust – stores, items, changes since an anchor,
  content into a file, items made, changed, moved and deleted.
- **Apple:** a File Provider extension runs only in an app signed by a development team, with an app group and a
  keychain group the app and the extension share. The builds are unsigned; falkOSS's team comes with its founding.
  **Built (2026-11-04), not yet run:** `native/apple/` – an `NSFileProviderReplicatedExtension` (`FileProvider/`), the
  same Swift for macOS and iOS, as the target `KernoidFileProvider` in both runners, linking the bridge's crate as a static
  library (`build-rust.sh`, a build phase). One domain per store (its identifier the store's id); the top of a store
  is the root container, its Trash the trash container. The working set is the whole store: changes come from
  `FileNode/changes` with kernoid's state as the anchor (too old: the system enumerates again). Deleting outside the
  Trash moves into kernoid's Trash, as the SDK's `sync` does – in somebody else's store into the owner's, seen or not;
  deleting in the Trash destroys. The app turns it on in the account ("Files in Finder", `kernoid_files`' `file_provider.dart`,
  the channel `dev.kernoid.kernoid/fileprovider`): it signs in once more in the browser and hands that login to the
  extension through the shared keychain – never its own, since kernoid rotates refresh tokens. The system may run the
  extension of each domain in a process of its own, so the extension's calls hold a lock in the app group's container
  – content on its way only while its session is taken (2026-12-24), so that a large file holds up nothing –, the core
  renews nothing in the background (`renew: false`), and a process opens again with the newest kept login when it
  changed or the access token expired.
  The groups need a team: `Signing.xcconfig` (`KERNOID_SIGNED`) picks the entitlements with or without them, and
  unsigned builds – CI's – take those without.
  **OPEN**: running and testing it with a team (a maintainer's personal one until falkOSS's), vaults on spaces with it;
  files in vaults on spaces still go one after another under the lock, as the device's store of vaults is written by one
  process at a time; changes from the server reach the system only when it asks or the app signals (after its own file
  list loads) – push to the extension; progress and cancelling of transfers; the extension's memory limit on iOS; a
  domain per store of one account only (several accounts); the name of the trash container (English only); whether the
  system really runs the domains in processes of their own.
- **Besides the shells:** a folder kept in step by the app itself, on every desktop (Linux's row above) – the SDK's `sync`
  in the app's process through the bridge, a round every few minutes and on demand, a folder chosen per store in the
  account (`kernoid_files`' `sync_folders.dart`). On macOS the sandbox gives `files.user-selected.read-write`
  and a security-scoped bookmark keeps the folder across starts; **OPEN**: whether a bookmark of an ad-hoc signed build
  survives an update. Rounds follow kernoid's pushes and changes in the folder; a tray icon and start at login keep it
  going without the window.

**Android, built (2026-11-04):** the DocumentsProvider needs no signing team – it runs in the app's own process and
reaches the core (`rust/src/provider.rs`) through two JNI functions written with the jni crate
(`rust/src/provider/jni.rs`, MIT OR Apache-2.0, already a dependency of the HTTP client on Android).
`KernoidDocumentsProvider` (Kotlin) shows one root per store, lists, opens (content fetched into the cache; written
content uploaded when the file is closed), creates, renames, moves within a store and deletes into the store's Trash; a
vault it cannot open is listed as locked. It has a login of its own: the account page signs in once more with OpenID
Connect and hands that login over (`kernoid_files`' `documents_provider.dart`); the provider keeps it encrypted with a
key of the Android Keystore and keeps every renewal the core reports. The same JNI boundary hands the JVM to
rustls-platform-verifier, which the SDK checks certificates with on Android – needed by the app itself too; its Kotlin
part comes from the rustls project's Maven repository on GitHub. **Run 2026-11-13** in an emulator (Android Automotive
15, the only complete image at hand – no Files app there, so through the system's document picker): the app logs in (app
password and OpenID Connect, kept across a restart), verifies certificates, and the provider lists, opens, writes,
renames, moves and deletes into the Trash; files lacked rights until the core gave them their directory's. **OPEN**: a
phone image or device and the real Files app; the system's browser in the OpenID Connect login; changes made elsewhere
reach the Files app only when it asks again (no `changes` rounds or push yet); a file whose upload fails on close is
dropped, not kept for another try; moving between stores; search (`FLAG_SUPPORTS_SEARCH`), recent files, thumbnails; a
renewal in flight while the idle session closes (after a minute) is lost with it and ends the login.

**Windows (built 2026-11-04, not yet run on Windows):** the Cloud Files shell is Rust in the bridge's crate
(`rust/src/provider/cloud_files.rs`, the calls to Windows in `cloud_files/system.rs` with the `windows` crate) and a
client of the shells' core (`rust/src/provider.rs`) like the others. In the account, “Files in Explorer” makes a login
of its own with kernoid's login page – never the app's, as two holders would end it at the next renewal – which the
shell keeps in the app's support directory, protected with DPAPI, together with each store's anchor and tree.

- **Sync roots:** one per store below `%USERPROFILE%\kernoid` (`CfRegisterSyncRoot`, full hydration, the whole
  namespace placed by the shell – no FETCH_PLACEHOLDERS), connected while the app is open (`CfConnectSyncRoot`).
- **Placeholders:** a round every minute asks for `changes` since the anchor (all of a store when it is new or the
  anchor too old) and makes, renames, moves, updates or removes placeholders (`CfCreatePlaceholders`,
  `CfUpdatePlaceholder` with dehydration when the content changed at kernoid and not here). Locked vaults, the Trash
  and names Windows refuses are not shown.
- **Content:** FETCH_DATA fetches the item through the core into a temporary file and hands it over in pieces of 4 MiB
  (`CfExecute`, TRANSFER_DATA), with progress.
- **Changes in Explorer:** NOTIFY_DELETE puts the item into the store's Trash; NOTIFY_RENAME renames or moves it at
  kernoid (out of the stores, the Recycle Bin included: into the Trash; into another store: refused). New files and
  folders are found by a scan after each round, uploaded and turned into placeholders; changed files are uploaded
  again.

**OPEN**: run and test it on Windows at all (only type-checked so far, and only with the core stubbed: the C parts of
the crate do not build for `x86_64-pc-windows-msvc` on macOS); the registration with `StorageProviderSyncRootManager`
for Explorer's navigation pane and status icons; which access a handle needs for `CfConvertToPlaceholder` and
`CfUpdatePlaceholder`; whether the platform sends the provider's own renames and deletions back to it (guarded either
way); whether a placeholder moved out of a root is always hydrated first; conflicts kept as copies (today the newer
upload wins and the server keeps the older as a version); deletions while the shell does not run; stores no longer
reached; several accounts on one Windows user; moving between stores; vaults (section 6); push instead of a timer; a
provider started at login, without the app; the platform's own pin and free-up commands.

## 6. End-to-end encryption

End-to-end encryption is **a focus of the apps**. kernoid's server side is in
[KPR 0006](https://github.com/kernoid/kernoid/blob/main/kpr/0006-end-to-end-encryption.md): OpenPGP (RFC 9580) with
post-quantum keys (RFC 9980), keys made only by clients, protected copies of the secret key on the server, WKD and
Autocrypt, encryption of mail on arrival, vaults for files, encrypted calendars and address books. What a user of
Thunderbird or another client has to set up by hand – make a key, publish it, find the keys of others, carry the key
to the next device, remember to encrypt – the apps do **by themselves**, because they speak kernoid's own extension
(`https://kernoid.dev/jmap/openpgp`). In the apps end-to-end encryption has no switch: they understand it. The
settings of KPR 0006 exist for other software.

**One implementation:** `kernoid-crypt`'s `openpgp` (MIT, rpgp), the same library the web app uses as WebAssembly and the terminal
app as a library – here through `kernoid_bridge` for Dart and the C boundary of `rust/src/provider.rs` for the native shells. Secret keys stay in Rust
memory; Dart sees fingerprints, never key material.

| What | In the apps |
|---|---|
| **Key** | made at the first login when the account has none, kind `pqc` by default (KPR 0006, 4.1); the recovery code shown once and asked back |
| **Unlocking** | with the passkey the user logs in with (PRF extension, KPR 0006, 4.2) – nothing to type; a `device:` copy whose passphrase lives in the platform's key store – Keychain on macOS and iOS, Android Keystore, Windows (**OPEN**: DPAPI or TPM), Secret Service on Linux. This answers KPR 0006's **OPEN** “the platform's key store” for the native apps |
| **Next device** | logs in with a passkey and unlocks the stored copy; without one, the recovery code |
| **Mail, sending** | encrypted and signed automatically when every recipient has a key (`OpenPgpKey/lookup`, WKD for others); drafts and Sent encrypted to the sender; the compose view shows before sending whether a message goes end-to-end encrypted |
| **Mail, reading** | lists from `kernoid:encryptedSummary`, messages decrypted on the device with header protection (RFC 9788); signatures shown as verified or not |
| **Search** | over what the device has decrypted, in a local index that is itself encrypted at rest (**OPEN**: how – KPR 0006, 5.4) |
| **Vaults** | the File Provider extensions, the DocumentsProvider and the Windows and Linux providers decrypt names and content themselves, so vault files open in any program on the device; each is a device of its own, handed what it needs with its login (on Apple through the app group, which needs the signing team). Every new vault is one on a space of kernoid's relay (KPR 0006, 10); who it is shared with becomes a member of the space |
| **Encrypted calendars and address books** | decrypted on the device; free/busy and queries by time computed there; invitations to people outside sent by the app (KPR 0006, 7) |
| **Links** to files in vaults | the file's session key in the URL fragment (KPR 0006, 6) |
| **Tenant recovery** | when the tenant's policy requires it, the apps store the `tenant` copy (KPR 0006, 8.2). Making the tenant's recovery key and restoring an account's key are administration – the terminal app and the web app, not these apps |

**Trust:** the apps are the answer to KPR 0006, 9 – their code does not come from the server they protect against.
Builds are made in CI from tagged source; **OPEN**: reproducible builds and published hashes, so that what a store
delivers can be checked against the source.

**OPEN**: passkeys with PRF from Flutter – no package known to support it, so likely a native part per platform
(Apple's AuthenticationServices, Android's Credential Manager; Windows and Linux: which authenticators offer PRF).

## 7. Building blocks

| Block | Choice | Licence | Note |
|---|---|---|---|
| UI | Flutter 3.50, Dart 3.14, its `widgets` layer only – no Material, no Cupertino (decided 2026-11-13); kernoid's own widgets in `kernoid_ui` | BSD-3-Clause | one code base for five platforms, accessibility on all of them; the look is the web app's on every platform |
| Dart ↔ Rust | flutter_rust_bridge 2.13 | MIT | async and streams in both directions |
| Swift/Kotlin ↔ Rust | a C boundary by hand: JSON through two C functions (`rust/src/provider.rs`), JNI for Kotlin | MIT | chosen 2026-11-04 instead of UniFFI 0.32 (MPL-2.0, file-level copyleft) |
| Kotlin ↔ Rust (built) | JSON messages over JNI, jni 0.22.4 | MIT OR Apache-2.0 | the core of the shells (`rust/src/provider.rs`); jni came already with the HTTP client on Android |
| Certificates on Android | rustls-platform-verifier 0.7.1 and its Kotlin part 0.2.0 (the rustls project's Maven repository on GitHub) | MIT OR Apache-2.0 | the verifier of the SDK's HTTP client; the JVM is handed to it at start, the Kotlin part's version checked against the bridge's `rust/Cargo.lock` |
| Async runtime, HTTP | tokio, and kernoid's own HTTP/1.1 client `kernoid-http` with rustls (AWS-LC, post-quantum key exchange preferred) – through kernoid's SDK | MIT/Apache-2.0, ISC | async – the engine waits on many transfers and push at once |
| Local state | SQLite | public domain | one file on every system |
| Sign-in | OIDC with PKCE as a public client; tokens in the system's keychain | – | as KPR 0023, 1 describes for kernoid's apps |
| Viewing files | pdfrx_engine 0.7 with pdfium_flutter 0.4 (PDFium, prebuilt and fetched at build time with its hash), the pages drawn by the app itself – pdfrx's viewer brings Material; text and pictures by Flutter | MIT; PDFium BSD-3-Clause/Apache-2.0 | audio and video go to another app of the system (decided 2026-11-04): no player on all five systems without LGPL libraries; share_plus 13.3 (BSD-3-Clause) for the share sheet on phones |
| Dropping files | desktop_drop 0.8.4 – 0.9 needs a cross_file that file_selector does not take yet | Apache-2.0; on Linux dbus (MPL-2.0, file-level copyleft, Dart source unchanged) | moving inside the app with Flutter's own drag and drop |
| Windows' Cloud Files, DPAPI | `windows` 0.62 (Microsoft), only built for Windows | MIT OR Apache-2.0 | the Explorer shell of section 5 |
| Tray, start at login | tray_manager 0.5.3 and window_manager 0.5.2 – 0.6 and later build a native library (nativeapi) on every platform; start at login without a package (SMAppService, the registry, XDG Autostart) | MIT; on Linux the system's libayatana-appindicator (LGPL, linked as WebKitGTK is) | decided 2026-11-04 |

All versions are exact and at least two weeks old when taken, as in kernoid.

## 8. Distribution

- **Releases** as tags `vX.Y.Z` with `CHANGELOG.md`; archives and installers on GitHub from the start.
- **Stores:** App Store for iOS **and macOS**; Google Play and F-Droid; Flathub; Microsoft Store (**OPEN**: Cloud Files
  from a packaged app). Outside the stores, macOS builds are signed and notarised with falkOSS's Developer ID and
  Windows builds signed – once falkOSS is founded.
- **Name and icon** from `kernoid/brand` as copies under CC BY-ND 4.0, as in the other repositories.

## 9. Principles

- Everything the apps can do, kernoid offers to every client – no private API for first-party apps.
- No telemetry, no third-party services. Push (KPR 0019, 8 to 12, decided 2026-10-30): UnifiedPush and Web Push need no
  setting; APNs and FCM only where the operator set their own keys or a relay – nothing by default, and falkOSS runs
  no relay for now.
- English source strings, translations beside them (en, de).
