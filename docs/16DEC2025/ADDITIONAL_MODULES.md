# Additional Modules Not Covered in Core Docs

This addendum lists modules present in the codebase that are not described in
`README.md`, `CODEBASE_ARCHITECTURE.md`, or `NEW-UI.md`.

## Feature/Flow Modules

- `lib/beacon/`
  - Beacon permissions/state handling and view(s) for beacon-related flows.
- `lib/assistive_touch/` and `lib/assistive_touch.dart`
  - Assistive touch overlay and QR helper functionality.
- `lib/passcode/`
  - Passcode/PIN entry popups and related UI.
- `lib/popup/`, `lib/popup_browser.dart`, `lib/popup_reward.dart`
  - Popup flows (share link, rewards, points transfer, weather, etc.).

## UI/Navigation Infrastructure

- `lib/persistentBottomNavigationBar/`
  - In-repo custom/extended persistent bottom nav implementation.
- `lib/screens/Navbar.dart`
  - Legacy or alternate navbar screen implementation.
- `lib/custom-widget-tabs.widget.dart`
  - Custom tab widget utilities.

## App Update/Upgrade

- `lib/upgrader/`
  - Local copy of the upgrader package logic and UI.

## Firebase Variants

- `lib/firebase_options.custom.dart`
  - Additional Firebase options/config variant beyond the default file.

## Misc/Legacy

- `lib/screens/sample.dart`
  - Sample/experimental screen (not referenced in docs).

