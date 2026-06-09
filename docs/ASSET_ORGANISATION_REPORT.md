# KBBC Asset Organisation Report

**Date:** 9 June 2026  
**Scope:** Asset folder reorganisation, centralised constants, reference cleanup (no UI/business logic changes).

---

## Executive summary

| Metric | Before | After |
|--------|--------|-------|
| Asset files on disk | 362 | 359 |
| Top-level asset folders | 15+ scattered (`common/`, `footer/`, `new_ui/`, …) | 6 organised under `assets/images/` |
| Central registry | Split across `asset_images.dart` + `app_assets.dart` | Single source: `lib/app/constant/asset_images.dart` |
| Hardcoded paths in active UI Dart | ~42 | 0 (excluding comments & pre-existing broken dev paths) |
| Confirmed unused assets removed | — | 3 (`assets/splash.png`, `assets/appIcon/*`) |

---

## New folder structure

```text
assets/
├── fonts/                          # Unchanged
├── wallet/                         # Payment wallet buttons (unchanged)
└── images/
    ├── logos/                      # App & venue logos, app icon sources
    ├── defaults/                   # Fallback / default images (was defaultimages/)
    ├── backgrounds/                # Splash, headers, screens, shapes, learning pages
    │   ├── learningpages/
    │   ├── screens/
    │   │   └── wtlc/
    │   └── shapes/
    ├── placeholders/               # Solid / fallback placeholders
    ├── icons/                      # All icon SVGs/PNGs
    │   ├── footer/                 # Legacy footer tab icons
    │   ├── home/
    │   ├── inbox/
    │   ├── profile/
    │   │   └── edit/
    │   ├── popup/
    │   ├── favourites/
    │   ├── listitemempty/
    │   ├── header/                 # Figma header icons (menu, location, notification)
    │   ├── common/                 # Shared icons (e.g. fill-heart)
    │   └── new_ui/                 # TwinStars / WTLC design-system icons
    └── animated/                   # GIFs & Lottie JSON (was new_ui/animated/)
```

---

## Path migration map (representative)

| Old path | New path | Used |
|----------|----------|------|
| `assets/common/wtlc_logo.svg` | `assets/images/logos/wtlc_logo.svg` | Yes |
| `assets/common/wtlc_white_logo.svg` | `assets/images/logos/wtlc_white_logo.svg` | Yes |
| `assets/common/splash_fullscreen.png` | `assets/images/backgrounds/splash_fullscreen.png` | Yes |
| `assets/common/contentbg.png` | `assets/images/backgrounds/contentbg.png` | Yes |
| `assets/common/appicon.png` | `assets/images/logos/appicon.png` | Yes (launcher) |
| `assets/images/header/topheader.png` | `assets/images/backgrounds/topheader.png` | Yes |
| `assets/images/logo/primary.svg` | `assets/images/logos/primary.svg` | Yes |
| `assets/defaultimages/*` | `assets/images/defaults/*` | Yes (via `DefaulImage`, `AppImages`) |
| `assets/footer/*` | `assets/images/icons/footer/*` | Yes (`FooterImages`) |
| `assets/home/*` | `assets/images/icons/home/*` | Yes (`HomeImages`) |
| `assets/inbox/*` | `assets/images/icons/inbox/*` | Yes (`InboxImages`) |
| `assets/profile/*` | `assets/images/icons/profile/*` | Yes (`ProfileImage`) |
| `assets/popup/*` | `assets/images/icons/popup/*` | Yes (`PopupAsset`) |
| `assets/favourites/*` | `assets/images/icons/favourites/*` | Yes (`Favourite`, `BrandingAssets`) |
| `assets/listitemempty/*` | `assets/images/icons/listitemempty/*` | Yes (`ListEmptyImages`) |
| `assets/icons/*` | `assets/images/icons/header/*` | Yes (`BrandingAssets`) |
| `assets/new_ui/icons/*` | `assets/images/icons/new_ui/*` | Yes (`AppAssets`) |
| `assets/new_ui/screens/*` | `assets/images/backgrounds/screens/*` | Yes (`AppAssets`) |
| `assets/new_ui/shapes/*` | `assets/images/backgrounds/shapes/*` | Yes (`AppAssets`) |
| `assets/new_ui/animated/*` | `assets/images/animated/*` | Yes (`AppAssets`) |
| `assets/black.png` | `assets/images/placeholders/black.png` | Yes (`BrandingAssets.blackPlaceholder`) |
| `assets/learningpages/*.png` | `assets/images/backgrounds/learningpages/*.png` | Yes (`learning.dart`) |
| `assets/common/fill-heart.svg` | `assets/images/icons/common/fill-heart.svg` | Yes |

---

## `asset_images.dart` updates

**File:** `lib/app/constant/asset_images.dart`

- Added organised base path constants: `logosAssetImage`, `backgroundsAssetImage`, `placeholdersAssetImage`, `walletAssetImage`.
- Updated legacy class paths to new folder layout.
- **Fixed broken references:**
  - `ProfileImage.profileDefault` → `default_profile.png` (was `profile_default.png`)
  - `InboxImages.refreshUpdate` → inbox folder (was incorrectly pointing at `home/`)
  - `Favourite.favourites` → `heart.svg` (file `favourites.svg` never existed)
  - `AppImages.homebg` / `splashbg` → `backgrounds/` (were under `common/`)
- **New classes:**
  - `BrandingAssets` — logos, splash, header, wallet, theme fallbacks
  - `OnboardingAssets` — onboarding illustration paths
  - `AppAssets` — merged from `app_assets.dart` (full new UI / WTLC catalogue)

**Backward compatibility:** `lib/new_ui/theme/app_assets.dart` now re-exports `AppAssets` from `asset_images.dart`.

---

## Direct asset paths replaced

| File | Change |
|------|--------|
| `lib/new_ui/theme/theme_service.dart` | Theme logo/splash paths → `BrandingAssets.*` |
| `lib/new_ui/theme/app_colors.dart` | Default fallback paths → `BrandingAssets.*` |
| `lib/new_ui/screens/onboarding_screen.dart` | 21 hardcoded paths → `AppAssets.*` / `OnboardingAssets.*` |
| `lib/new_ui/widgets/header/app_header.dart` | Header bg & icons → `BrandingAssets.*` |
| `lib/new_ui/widgets/cards/membership_info_card.dart` | Logo/profile fallbacks → `BrandingAssets.*` |
| `lib/new_ui/widgets/popups/qr_code_popup.dart` | Logo & ID icon → `BrandingAssets` / `AppAssets` |
| `lib/new_ui/pages/notifications_page.dart` | Notification type icons → `AppAssets.wtlc*` |
| `lib/app/presentation/home/view/home_page.dart` | Category map → `AppAssets.icon*` |
| `lib/bubble/selet_bubble.dart` | Category map → `AppAssets.icon*` |
| `lib/screens/Navbar.dart` | Nav bar fallbacks → `AppAssets.navBarBg` / `qrButton` |
| `lib/push/rxp2app.dart` | Splash assets → `BrandingAssets.*` |
| `lib/app/presentation/home/view/quickviewwidget.dart` | Logo → `BrandingAssets.wtlcLogo` |
| `lib/profilescreen/interest.dart` | Check icon → `BrandingAssets.favouritesCheck` |
| `lib/popup/popup.dart` | Black overlay → `BrandingAssets.blackPlaceholder` |
| `lib/app/presentation/common/widgets/textfield.dart` | Wallet buttons → `BrandingAssets`; name field prefix uses `AppAssets.wtlcFormUser` (replaces missing `name_icon.png`) |
| `pubspec.yaml` | Splash/launcher paths + simplified asset declarations |
| `native_splash.yaml` | Fixed missing `wtlc_white_logo.png` → `splash_screen_logo.png` |

---

## Files updated (complete list)

- `lib/app/constant/asset_images.dart`
- `lib/new_ui/theme/app_assets.dart`
- `lib/new_ui/theme/theme_service.dart`
- `lib/new_ui/theme/app_colors.dart`
- `lib/new_ui/screens/onboarding_screen.dart`
- `lib/new_ui/widgets/header/app_header.dart`
- `lib/new_ui/widgets/cards/membership_info_card.dart`
- `lib/new_ui/widgets/popups/qr_code_popup.dart`
- `lib/new_ui/pages/notifications_page.dart`
- `lib/app/presentation/home/view/home_page.dart`
- `lib/app/presentation/home/view/quickviewwidget.dart`
- `lib/app/presentation/common/widgets/textfield.dart`
- `lib/bubble/selet_bubble.dart`
- `lib/screens/Navbar.dart`
- `lib/push/rxp2app.dart`
- `lib/profilescreen/interest.dart`
- `lib/popup/popup.dart`
- `pubspec.yaml`
- `native_splash.yaml`
- Documentation: `docs/THEME_DOCUMENTATION.md`, `docs/navbar_*.md`, `docs/sample_theme.json`, `docs/splash_screen_black_screen_fix.md`, `scripts/README.md`

---

## Removed assets (confirmed unused)

| Asset | Reason |
|-------|--------|
| `assets/splash.png` | Duplicate of `assets/images/backgrounds/splash.png` |
| `assets/appIcon/appIcon.png` | Duplicate of `assets/images/logos/appicon.png` |
| `assets/appIcon/icon_bg.png` | Never referenced |

**Not removed:** ~70 design-system assets declared in `AppAssets` but not yet wired in UI (guidance icons, WTLC profile-settings icons, sample card images, etc.). These are kept for future screens.

**Not removed:** `assets/fonts/*` (required by `pubspec.yaml`).

---

## Duplicate assets (kept intentionally)

TwinStars and WTLC variants share many icon names across:

- `assets/images/icons/new_ui/common/` vs `assets/images/icons/new_ui/wtlc/common/`
- `assets/images/icons/new_ui/payment/` vs `assets/images/icons/new_ui/wtlc/payment/`
- Legacy `assets/images/icons/footer/home.svg` vs `assets/images/icons/new_ui/footer/Home.svg`

Both sets are referenced by different code paths (legacy tabs vs new bottom nav). Consolidation deferred to avoid visual regressions.

---

## Broken / skipped references

| Path | Location | Action |
|------|----------|--------|
| `assets/sample.json` | `lib/profilescreen/pointvalidity.dart` | **Skipped** — file never existed in repo; feature may be dev-only |
| `assets/pdf/file-example.pdf` | `lib/app/presentation/common/pages/pdfviewer.dart` | **Skipped** — dev/demo PDF viewer; no file on disk |
| `assets/images/icons/header/custom_icon.svg` | `popup.dart` doc comments only | No change (documentation examples) |
| `assets/images/icons/header/game_loss.svg` | `popup.dart` doc comments only | No change |
| `assets/sendapplink/`, `assets/gsl/` | `asset_images.dart` base constants | Legacy folders never populated; constants retained for compatibility |

---

## Risky / notable changes

1. **`native_splash.yaml`** — switched from non-existent `wtlc_white_logo.png` to `splash_screen_logo.png`. Visual may differ slightly on cold start; both are WTLC-branded.
2. **Name field prefix icon** (`textfield.dart`) — replaced missing `name_icon.png` with `AppAssets.wtlcFormUser` SVG via `svgPicture()`. Minor visual change vs broken/missing asset.
3. **`Favourite.favourites`** — remapped to `heart.svg` (original `favourites.svg` was missing). Constant was unused in codebase.
4. **Theme JSON / docs** — paths updated in markdown/JSON samples; remote theme payloads from API may still send old paths until server config is updated.

---

## `pubspec.yaml` asset declarations (after)

```yaml
assets:
  - assets/images/logos/
  - assets/images/defaults/
  - assets/images/backgrounds/
  - assets/images/placeholders/
  - assets/images/icons/
  - assets/images/animated/
  - assets/wallet/
  - assets/fonts/
```

---

## Validation

```bash
flutter pub get    # ✅ Success
flutter test       # ✅ 14 tests passed
flutter analyze    # ✅ No asset-related errors (581 pre-existing infos/warnings unrelated to this change)
```

**Suggested manual check:** Run the app and verify splash screen, header icons, bottom navigation, onboarding carousel, membership card logos, and wallet buttons load without asset errors.

---

## Usage classes quick reference

| Class | Purpose |
|-------|---------|
| `AppImages` | Legacy placeholders & splash backgrounds |
| `DefaulImage` | Default close/profile images |
| `FooterImages` | Legacy footer tab SVGs |
| `HomeImages` | Home header / weather icons |
| `InboxImages` | Inbox & notification icons |
| `ProfileImage` | Profile screen icons |
| `Favourite` | Favourites category icons |
| `PopupAsset` | Popup / smart-code icons |
| `ListEmptyImages` | Empty-state list icons |
| `BrandingAssets` | WTLC/K-Sharks branding & theme fallbacks |
| `OnboardingAssets` | Onboarding screen illustrations |
| `AppAssets` | New UI + WTLC design-system catalogue |

**Usage example:**

```dart
import 'package:wtlc/app/constant/asset_images.dart';

Image.asset(BrandingAssets.wtlcLogo);
SvgPicture.asset(AppAssets.iconSports);
```
