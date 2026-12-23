<!-- SPDX-License-Identifier: MIT -->
# Changelog

What changes from release to release of kernoid's apps. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/); versions follow [Semantic Versioning](https://semver.org) and
go with kernoid's – the apps 0.2.0 belong to kernoid 0.2.0.

## [0.10.0] – 2026-12-23

Belongs to kernoid 0.10.0. The apps had no release 0.9.0: what was prepared for it is part of this one. The app is built
on kernoid's app kit 0.10.0, whose Rust SDK has fewer crates – the bridge takes `kernoid-client` with its features `sync`
and `keystore`, `kernoid-crypt` with `openpgp` and `kernoid-spaces` with `vault` (until 0.8 `kernoid-sync`,
`kernoid-e2e` and `kernoid-vault`) – and speaks HTTP through kernoid's own client (`kernoid-http`) instead of reqwest.

### Added

- **Tasks**, where the server offers them (kernoid 0.10.0): the task lists one reaches, shared ones too – made, renamed
  and, after a question that says how many tasks go with it, deleted –, tasks added in one line or with notes, due date,
  priority, reminder and repetition, subtasks, ticking off (of a series one instance; then the next is to do) and undoing
  that, moving to another list. What is open comes first, what is done is folded away, what is overdue stands out.
  Changes made elsewhere show by themselves; reminders show while the app is open.
- **End-to-end encrypted task lists, calendars and address books:** with the account's key unlocked they are read and
  changed, and lists made; with it locked the app says so and unlocks. kernoid reads nothing in them: it sends no
  reminders and no invitations, and what is in them stays there. Encrypted calendars and address books are made in the
  web app or the terminal app.
- A new contact goes to the address book one chooses.
- **Calendar, contacts and tasks without a mailbox**, for accounts that have the service `calendars` and no mail.
  Nobody can be invited from such a calendar; the event says so.
- Where a hold of the organisation keeps something from being deleted, the app says that, in the person's language.
- **Mail, calendar, contacts and files show new mail and changes made elsewhere by themselves**, without pulling.
- **Notifications**, where the server keeps them: the inbox of notices from kernoid and from programs built on it, behind
  a bell with the number of unread ones – on a phone behind the account. A notice is marked read or unread, deleted, or
  opened: a reminder leads to its task, others to their page or their link in the browser. On the account page one
  chooses by kind how else one hears of them – with a login through the browser. Notices sealed for another program are
  not shown, and the app does not yet notify while it is closed.

### Changed

- The login is kept in the system's key store by the kit's own code instead of flutter_secure_storage – the Keychain on
  macOS and iOS, the Credential Manager on Windows, the Secret Service on Linux through kernoid's own D-Bus client, the
  Android Keystore – and the icons come from the kit's own font (`KIcons`) instead of lucide_icons_flutter.
- **Every new vault is one on a space.** The button for a new vault is there when kernoid runs its relay and the login
  is through the browser (OpenID Connect); a login with an app password offers none. Vaults of the OpenPGP kind open as
  before and move onto a space from their menu.
- **A series that moves takes its single changes along** – events and tasks changed, ticked off or removed one by one –,
  and before a change of the rhythm loses some, the app says how many and asks.
- Files attached to events and tasks and the pictures of contacts, which the web app shows, are not shown here yet; they
  stay when the app changes what they belong to.
- **Signing out takes the stores out of Finder, the Files app and Explorer** and ends the logins made for them; copies
  opened in other apps are removed then, and at the next start.
- Leaving a message that is not sent yet asks first.
- Building on Linux no longer needs `libsecret-1-dev`.
- `scripts/kit.sh` overrides only the packages of the kit that `pubspec.yaml` names – not the kit's others, like the
  SDK for apps by others, which would come into the build with it.

### Fixed

- **What is deleted in a folder somebody shared goes into the owner's trash** – in the app, in folders kept in step and in
  the system's file manager, where it was destroyed when that trash did not show. The app asks before anything goes for
  good; what may not be deleted shows again in Finder and the Files app.
- **A message goes out as the app showed it:** if it turns out not to be encrypted after all, the app asks first.
- **An encrypted message is shown to be from the address it was delivered from.** Another sender named inside is a warning.
- Moving, deleting and emptying in mail concern the mailbox shown; an email that is in others stays there.
- **Finder and the Files app: a large file on its way no longer holds up everything else** in every store; only files in
  vaults on spaces still go one after another. (Files in Finder needs a signed build.)
- A round of folder sync or a file going into or out of a vault no longer keeps mail and calendars waiting; one folder that
  fails does not keep the others from being synced, and a folder that is gone deletes nothing at kernoid.
- On desktops a file that would run a program is saved, not opened.
- Changing a contact keeps labels and values the app does not show; changing an event keeps answers and roles.
- Days in the calendar begin at midnight across changes of the clock.
- **On phones and tablets** the bar on top had to share its height with the system's status bar: on an iPhone hardly
  anything was left of it. Beside the side bar of a tablet, mail and files lay below the status bar.
- An event made in another time zone moved by the hours between when anything in it was changed.
- Changing one event of a series again no longer loses what else it had of its own, like a file attached to it.
- The trail of a folder begins at the left; people in mail have the initials and the colour the web app gives them.

### Upgrading

- **Log in once more after the update:** a login kept by an earlier version (by flutter_secure_storage) is not carried
  over. Vaults on spaces of the device are opened again with their codes.

## [0.8.0] – 2026-12-16

Belongs to kernoid 0.8.0. The app is built on kernoid's app kit 0.8.0; the kit's Flutter packages are unchanged apart
from their version, and the app does not yet use the foundation's new offline spaces. Nothing to change for users.

## [0.7.0] – 2026-11-26

Belongs to kernoid 0.7.0. The app is built on kernoid's app kit 0.7.0; its Rust library now comes from the kit's
package `kernoid_native`.

### Upgrading

- **Vaults on spaces do not carry over** (kernoid's changelog, 0.7.0): the format of the foundation's streams changed
  throughout, and the app talks only to kernoid 0.7.0 or newer for them. A vault on a space is made anew and filled
  again; vaults of the OpenPGP kind and everything else are untouched.

## [0.6.0] – 2026-11-21

Belongs to kernoid 0.6.0. The app is built on kernoid's app kit 0.6.0: calendars and contacts read and written by
kernoid's own library (`kernoid-pim`), mail by `kernoid-mime` – a changed event of a series now shows on its day –, one
HTTP stack for vaults on spaces. Nothing to change for users.

## [0.5.1] – 2026-11-20

Belongs to kernoid 0.5.1 (0.5.0 was never released).

### Added

- **Vaults on spaces** (kernoid RFC 0010, 5): new vaults are kept end to end with post-quantum keys in a space of
  kernoid's relay – the server sees neither names nor how many files there are. A vault opens in a view of its own
  with folders, uploads, the viewer, renaming, moving and its own trash; it is renamed in its space. An existing
  OpenPGP vault moves onto a space beside it (**Move onto a space**), the old one kept until it is removed.
- Sharing such a vault makes those shared with members at their level – reading, editing, or editing and sharing on
  –, groups through their members; a share changed elsewhere reaches the vault when someone who may share opens it.
  Someone who may only read is offered nothing to change.
- The folders kept in step on the computer and the system's file manager (Finder, the Files app on Android, Explorer)
  keep and show vaults on spaces too – the file manager as a device of its own, handed what it needs with its login.
  On Apple's systems this waits for the signing team (the app group).
- What a device keeps of its vaults is sealed with a key in the system's key store, next to the login.

### Changed

- The app is put together from **kernoid's app kit** (kernoid 0.5, RFC 0011): its pages, the look, the strings and the
  Rust side are Flutter packages in kernoid/kernoid now, and the app shows the parts its server offers – against a
  kernoid that runs identity alone, only the account; against one without files, no files.

## [0.4.1] – 2026-11-19

### Fixed

- The account's own picture shows at the foot of the side bar and atop the account page, not only in the profile
  section; a new or removed picture shows there at once. As before, only a login of OpenID Connect reads it – with an
  app password the initials stand in for it.

## [0.4.0] – 2026-11-19

### Changed

- kernoid's SDK 0.4.0: dates and times with Jiff 1.0 in place of chrono and chrono-tz, which are no longer maintained
  (RUSTSEC-2026-0543, RUSTSEC-2026-0555). The bridge reads and writes them with Jiff too; what the app shows is the
  same.

### Fixed

- Linux: the app built again on systems whose libayatana-appindicator marks `app_indicator_new` (used by the tray)
  deprecated.

## [0.3.1] – 2026-11-14

### Changed

- No Material and no Cupertino any more: the app is built on Flutter's widgets layer and kernoid's own widgets alone –
  the frame, text fields with the platform's gestures and kernoid's selection handles and menu, dialogs, menus,
  choices, date and time pickers, switches, short notes, tooltips, pull to refresh. It looks the same on every system,
  as the web app does. PDFs are drawn page by page through pdfrx's engine (zoom with a pinch, the trackpad or Ctrl/⌘
  and the wheel; the wheel alone turns the pages) instead of pdfrx's viewer, which brings Material. `material_ui` and
  `cupertino_ui` are no longer dependencies.
- Flutter 3.50.0 with Dart 3.14 (from 3.47.8). Material and Cupertino come from their own packages, `material_ui`
  1.8.0 and `cupertino_ui` 1.1.4, as Flutter 3.50 deprecates `package:flutter/material.dart` and `cupertino.dart` –
  replaced the same day by kernoid's own widgets (above).

### Fixed

- kernoid's SDK 0.3.1: the folder kept in step stores its state with SQLite 3.54.1 (RUSTSEC-2026-0459, through
  rusqlite 0.41.1).
- The file shells (Android's Files app, Explorer, Finder) showed files read-only: kernoid gives rights on directories
  only, and the shells' core gave a file none. A file now has the rights of its directory, at the top of a store the
  store's – as the app's own file page has them –, and the Trash is neither renamed nor deleted. Found running the app
  and its DocumentsProvider in an Android emulator for the first time (Android Automotive 15 image).

## [0.3.0] – 2026-11-05

### Added

- Folders of this computer kept in step with the stores (desktops): chosen in the account, one per store, synced by
  kernoid's `kernoid-sync` every few minutes while the app is open and on demand – moves stay moves, transfers that
  broke off go on, both versions are kept when a file changed on both sides, vaults are synced while the key is
  unlocked. On macOS the app may now write to folders the user chose and keeps a bookmark to reach them again. A round
  follows soon after kernoid pushes a change of files or the folder changes here. While folders are kept in step, the
  app has an icon in the menu bar or notification area (tray_manager 0.5.3, window_manager 0.5.2) and closing the
  window only hides it; it can start with the computer (a login item on macOS, the registry's `Run` key on Windows,
  XDG Autostart on Linux). Needs kernoid's Rust SDK 0.3.0.
- Android: the stores in the Files app and every document picker (a DocumentsProvider) – one root per store, files
  opened, written, made, renamed, moved within a store and deleted into the Trash; vault items listed as locked.
  Switched on in the account with a sign-in of its own; signing out of the app removes it again. Not yet tried on a
  device.
- Files in Explorer (Windows, not yet tried on Windows): the stores as cloud folders below `%USERPROFILE%\kernoid`
  through the Cloud Files API – files show at once and are downloaded when opened; deleting, renaming, moving, new and
  changed files reach kernoid. Set up in the account with a login of its own, kept protected with DPAPI; runs while
  the app is open.
- The stores in Finder and the Files app (macOS, iOS): a File Provider extension, one place per store, files shown
  before they are downloaded and fetched when opened, made, changed, moved and deleted there – deleted into kernoid's
  Trash, from there for good. Turned on in the account ("Files in Finder"), it signs in once more in the browser, as
  the extension keeps a login of its own. Vaults are shown locked. The builds are unsigned and the extension needs a
  signing team to run, so it is **not usable yet**.

### Fixed

- Android: certificates are checked against the system's trust store – rustls-platform-verifier, which reqwest uses,
  is now handed the JVM when the app starts. Without it no connection could be verified (**OPEN**: not yet tried on a
  device).
- The core of the file shells hands a renewed login over with an error answer too; before, the renewal was lost and
  the shell's login ended at its next start.

## [0.2.3] – 2026-11-04

With kernoid 0.2.3 and its Rust SDK (`kernoid-client`, `kernoid-e2e` 0.2.3 from crates.io): files as far as the web app
has them – a viewer, dragging and dropping, whole folders, vaults. The builds are still **not signed** – for testing,
not for data that matters.

### Added

- A viewer for files: text (the first megabyte), pictures to zoom and PDFs (pdfrx) open in the app; audio, video and
  everything else go to another app of the system – the one for its type on desktops, the share sheet on phones.
- Files dropped onto the list are uploaded where it is (desktop_drop); on desktops a file or folder is moved by
  dragging it onto a folder or onto a step of the path above the list.
- Vaults (RFC 0006, 6): folders only their members read, made in the app with the account's key – names and contents
  encrypted and decrypted on the device, a vault's key given to the people it is shared with, the key unlocked from
  the list when it is needed. In a vault there are no links, versions or copies, and nothing moves out of it but into
  the trash, as in the web app. Needs kernoid's Rust SDK 0.2.3.
- Whole folders are uploaded – dropped onto the list or, on desktops, chosen with a button –: a folder of the same
  name there is filled, not made twice, and the systems' own files (`.DS_Store`, `Thumbs.db`, `desktop.ini`) are left
  out.

### Changed

- In a vault the list shows no size: the server knows only that of the encrypted content.
- The integration test waits for what it taps and checks what it types – it failed now and then at the first login.

## [0.2.2] – 2026-10-31

With kernoid 0.2.2 and its Rust SDK (`kernoid-client`, `kernoid-e2e` 0.2.2 from crates.io): kernoid's own look, and
mail, files and the account as far as the web app has them. The builds are still **not signed** – for testing, not for
data that matters.

### Changed

- On kernoid's Rust SDK 0.2.2 (`kernoid-client`, `kernoid-e2e` from crates.io), released with kernoid 0.2.2.
- kernoid's own look instead of Material's: the web app's colours (dark, and light when the system is), IBM Plex,
  Lucide icons, a side bar with the word mark on wide screens and a bar of the sections on narrow ones, and widgets of
  its own (`lib/ui`). Mail shows its folders as a tree, its messages with avatars and an unread mark.

### Added

- Shared mailboxes: each one the user may read appears under its name with its folders; its messages are read,
  answered and forwarded from the user's own account (a forward fetches their attachments from the shared mailbox).
- Searching mail, over the whole mailbox.
- Several messages at once – Ctrl or ⌘ and Shift on desktops, a long press on phones –: marked read or unread,
  flagged, moved to a folder, deleted (into the Trash; out of the Trash or Junk for good, once confirmed).
- Mail folders are made, renamed, moved and deleted (with their messages, once confirmed), and the Trash and Junk
  emptied – from a folder's menu (right click, or a long press on phones; a page of its own on phones), in the own
  mailbox and in shared ones the user may change.
- A refused login says that the address or the app password is wrong, in the user's language.
- Files as the web app has them: the own store, the tenant's drives and what others share, side by side on wide
  screens and in a menu on phones; new folders, uploads with their progress, searching names and contents; for each
  file or folder, as far as the user's rights go: sharing with people and groups, links for people without an account
  (with an expiry and a password), versions (saved, or made current again), moving – and copying to another store –,
  renaming, deleting into the Trash and out of it for good. OPEN: vaults, a viewer, dropping files onto the window.
- The account page in kernoid's look: light, dark or as the system (kept on the device), the vacation response with
  its dates, subject and text, the end-to-end key; with a login of OpenID Connect also the name, the picture, the
  language of kernoid's emails and the mail settings (the address mail comes from, undo sending, how long the Trash
  keeps mail) – with an app password, given to other programs, those stay in the web app. Password, second factors,
  passkeys, app passwords and sessions are the web app's, a click away. OPEN: cutting a picture to a square.

- The platforms of falkOSS's starter pack: macOS 27 and later on Apple silicon only (no Intel build – half the build
  and the app's size), iOS 27 and later, Android 13 (API 33) and later on 64-bit ARM only, Windows 11 and later on
  x64, Linux on x64 and arm64.

## [0.2.1] – 2026-10-31

With kernoid 0.2.1 and its Rust SDK (`kernoid-client`, `kernoid-e2e` 0.2.1 from crates.io). The builds are still
**not signed** – for testing, not for data that matters.

### Added

- One event of a series is changed or deleted on its own, or the whole series – the app asks which.
- A month view of the calendar, with the chosen day's events beside the grid (below it on phones).
- Addresses and phone numbers of a contact carry their labels – work, private, and for a number mobile, fax and the
  like –, set in the form and shown on the contact.
- A forward of an end-to-end encrypted message carries its attachments – decrypted in memory, inside the encrypted
  forward, never on disk.
- HTML mail is shown formatted: nothing in it runs, images from the internet load only when asked for, and a link
  shows where it goes before it opens. The plain text is a tap away.

## [0.2.0] – 2026-10-30

The first release, a preview: one Flutter app for macOS, Linux, Windows and Android (iOS builds, but installs only
signed), on kernoid's Rust SDK from crates.io (`kernoid-client`, `kernoid-e2e` 0.2.0). The builds are **not signed** –
for testing, not for data that matters; the website says how to open them.

### Added

- Signing in with kernoid's login page in the system's browser (OpenID Connect – a passkey, a password or a second
  factor, as the organisation has it) or with an app password; the login is kept in the system's key store and
  resumed at start, and signing out revokes it.
- Mail: mailboxes, messages page by page, reading as text with attachments to save; writing plain text with Cc and
  Bcc, replies, replies to all and forwards (quoted in the user's language, the thread kept) and files attached.
- End-to-end encryption without setting it up: the key made in the app with a recovery code shown once, unlocked with
  that code; encrypted mail read and its signature checked on the device; messages encrypted and signed whenever every
  recipient has a key – the compose view says so before sending.
- Calendars: two weeks as a list of days, events made, changed and deleted, invitations answered and sent.
- Contacts: search; made, changed and deleted; writing to one.
- Files: the own store, drives and what is shared, directories, saving a file.
- English and German; light and dark following the system; a layout for wide windows and one for phones.

### Known gaps

Marked `OPEN` in [docs/plan.md](docs/plan.md), among them: files in the system's file manager (the native parts),
syncing a folder, unlocking with a passkey, one instance of a recurring event on its own, a month view, HTML mail,
forwarding the attachments of an encrypted message, signed builds and the app stores.

[Unreleased]: https://github.com/kernoid/apps/compare/v0.3.1...HEAD
[0.3.1]: https://github.com/kernoid/apps/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/kernoid/apps/compare/v0.2.3...v0.3.0
[0.2.3]: https://github.com/kernoid/apps/compare/v0.2.2...v0.2.3
[0.2.2]: https://github.com/kernoid/apps/compare/v0.2.1...v0.2.2
[0.2.1]: https://github.com/kernoid/apps/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/kernoid/apps/releases/tag/v0.2.0
