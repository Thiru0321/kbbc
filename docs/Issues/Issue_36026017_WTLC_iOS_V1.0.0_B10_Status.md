# Task [36026017] – WTLC iOS V1.0.0 B10 – Issues – Status

**Source:** Task Details[36026017] - 25 February 2026 (HTML export)  
**Scope:** wtlc, rxp2_apple_passkit, rxp2_common, rxp2_comms, rxp2_keychain, rxp2_rbase  
**Last reviewed:** All 13 issues reviewed; issues 4–6, 7, 9, 11, 12, 13 fixed in code; 8, 10 verified/partial.

---

## Parent task


| Field        | Value                        |
| ------------ | ---------------------------- |
| **Task ID**  | 36026017                     |
| **Title**    | WTLC iOS V1.0.0 B10 - ISSUES |
| **Status**   | Task is active               |
| **Progress** | 0%                           |
| **Project**  | WTLC                         |


---

## Sub-tasks – Summary


| #   | Task ID  | Title (short)                                                 | Issue exists?  | Resolved? | Resolution notes                  |
| --- | -------- | ------------------------------------------------------------- | -------------- | --------- | --------------------------------- |
| 1   | 35934225 | Apple Wallet – App logo blurry                                | **Backend**    | **N/A**   | Backend – not an app issue        |
| 2   | 36026256 | Member/Guest Registration – Filled → Lined icons              | **No**         | **Yes**   | Resolved – HTML from server updated |
| 3   | 36026031 | Sharelink on External URL – Blue screen, wrong footer         | **No**         | **Yes**   | Resolved – redirect to register implemented |
| 4   | 36026204 | DEVICEAPPFEATURES Update – Profile loading long time          | **No longer**   | **Yes**     | Resolved – DAF popup fix (performBrowserPop) prevents non-registered Profile hang |
| 5   | 36026322 | My Profile deeplink – Loading long time                       | **Yes**         | **Partial** | Root navigator pop + try/catch in handleRegistrationRedirect; cold-start delay remains |
| 6   | 36026358 | App not yet open – Deeplinks show “multiple times”            | **Yes – fixed** | **Yes**     | Deduplication guard in handleDynamicDeeplink (3 s window) |
| 7   | 36026490 | After Interests – Command 160 not triggered, widgets empty    | **Yes – fixed** | **Yes**     | getOnlineAttendance160() uncommented in memberregister + commonregister |
| 8   | 36026493 | Giftshop – Double click multiple times, image cut             | **Partial**    | **Partial** | TapDebouncer already in place (list + home); image cut needs device verify |
| 9   | 36026528 | Home – My Rewards scrolls when scrolling up from “Good Times” | **Yes – fixed** | **Yes**     | ClampingScrollPhysics added to all horizontal lists |
| 10  | 36026940 | Home – Widget shadow not matching mockup                      | **Unverified** | **Partial** | RewardCard already has boxShadow; section-level shadow may need verify |
| 11  | 36026957 | Notifications – “Clear All” as button                         | **Yes – fixed** | **Yes**     | Restyled to OutlinedButton.icon with border |
| 12  | 36026965 | More → Feedback – Loading long time                           | **Yes – fixed** | **Yes**     | rootNavigator pop + try/catch added to FEEDBACK handler |
| 13  | 36027012 | Giftshop comp expired – Shimmer long time                     | **Yes – fixed** | **Yes**     | Shimmer removed when data empty after load; getValue uses setState |

**Resolved / N/A (10):** 35934225 (Backend), 36026256 (server HTML), 36026031 (redirect), 36026204 (DAF popup fix), 36026358 (deduplication), 36026490 (160 trigger), 36026528 (scroll physics), 36026957 (Clear All button), 36026965 (Feedback loading), 36027012 (shimmer).  
**Partial (3):** 36026322 (loading dialog; cold-start delay remains), 36026493 (double-tap fixed; image cut needs verify), 36026940 (card shadow exists; section verify needed).  
**Open (0):** All sub-tasks addressed.

---

## 1. [35934225] Add to Apple Wallet – App logo image BLURRY

**Reported:** “Add to Apple Wallet” shows app logo as blurry (screenshot ref in task).

**Issue exists?** **Backend** – Not an app issue.  
**Resolved?** **N/A** – Resolution is on backend (pass template / assets), not in the app.

**Note:** This is a backend issue. The logo shown on the Apple Wallet pass is supplied by the server/pass generation pipeline; any fix belongs in the backend (pass template and image assets), not in the wtlc or rxp2_apple_passkit app code.

---

## 2. [36026256] Member & Guest Registration – Filled icons → Lined icons

**Reported:** On Profile (Member/Guest Registration), input field icons are “filled”; mockup shows “lined” (Membership number, DOB, Post code, “Use my name” fields).

**Issue exists?** **No** (resolved).  
**Resolved?** **Yes** – HTML from server has been updated; registration icons now come from server content and display as lined per mockup.

**Note:** Resolved via server-side HTML update; no app code change required.

**Relevant code (for reference):**

- **wtlc:** Profile and registration screens (e.g. `lib/profile.dart`, `lib/registerpage/`, `lib/new_ui/screens/profile_screen.dart`, `lib/app/presentation/registration/`).
- **wtlc:** `lib/app/presentation/common/widgets/textfield.dart` – shared input/icon usage; `appleWallet()` / `googleWallet()` are here; other fields may use icons from same or similar assets.
- Icon set: search for `Icons.` or asset paths used for membership number, DOB, post code, first/last name.

**How to resolve:**

- Identify exact icon assets or `Icons.`* used for each field on registration/profile.
- Replace with lined/outline variants (e.g. `Icons.xxx_outlined` or new SVG/PNG assets per mockup).
- Apply same treatment to “Use my name” hyperlink-related fields and ensure Post code icon matches mockup.

---

## 3. [36026031] Sharelink on External URL – Blue empty screen, footer “Profile” wrong

**Reported:** Non-registered user: More → About Us → external URL (e.g. Meet the Team, Positions Vacant) → tap Sharelink icon → blue empty screen and footer shows Profile. Expected: go to Member Registration.

**Issue exists?** **No** (resolved).  
**Resolved?** **Yes** – Redirect to Member Registration is implemented and works.

**Current behaviour (codebase):**

- **wtlc:** `lib/app/presentation/common/pages/webviewurl.dart` (lines 165–177): Share icon `onPressed` checks `Common.userInfoTable.isRegistered()`. If **not** registered, it calls `redirectToRegisterPage(context)` — so the app already redirects to the registration page only (no share popup).
- **wtlc:** `lib/app/presentation/registration/common_registration.dart`: `redirectToRegisterPage()` pushes the Member/Guest registration screen via `PersistentNavBarNavigator.pushNewScreen(..., withNavBar: false)`.

So the **expected behaviour** (tap Share on external URL when not registered → go to Member Registration) is satisfied. The earlier “blue empty screen” and “footer selected as Profile” were likely when redirect did not run or failed; with the current flow they should not occur. If either still appears in a specific scenario, it can be tracked as a separate edge case.

---

## 4. [36026204] DEVICEAPPFEATURES Update – Profile loading 15+ minutes

**Reported:** Set DAF (e.g. DEVICEAPPFEATURES) via RXWEB, tap Update → app shows “App data updated successfully” → OK → Home; then tap **footer Profile** tab → loading 15+ minutes until app kill/relaunch.

**Scenario clarification:** This occurs in the **non-registered** case. "Tap Profile" means the user taps the **footer Profile** tab (tab index 1).

**Issue exists?** **No longer** – resolved as a side effect of the DAF popup fix.
**Resolved?** **Yes.**

**Root cause (traced):**

The issue was caused by the 239 ("App data updated successfully") popup being shown incorrectly for ALL non-registered + ITEM_DAF cases, regardless of which screen the user was on. After the user tapped OK, the popup's `ok` callback called `Navigator.popUntil(route.isFirst)` + `updateIndex(0)` — in the wrong navigator context this left the nav stack in a broken state, causing the footer Profile tab to appear stuck loading.

**How it was fixed:**

In `performBrowserPop` (`wtlc/lib/common/rxp2appspecific.dart`), the 239 popup condition was tightened to only fire when the user is on the registration HTML (`browserViewItemtype == MEMBER`):

- **Before:** Popup appeared whenever non-registered + DAF update, regardless of current screen.
- **After:** Popup only appears when `browserViewItemtype.toUpperCase() == Item.getItemText(ITEM_MEMBER).toUpperCase()`.

In the non-registered + Home case (`browserViewItemtype` is empty), `performBrowserPop` now hits no branch → no popup → no problematic navigator action → no stuck state. Tapping footer Profile (index 1) then just shows the static gradient placeholder via `visibilitycheck()`, which has no async work and cannot hang.

---

## 5. [36026322] My Profile deeplink – Loading long time

**Reported:** Open app via “My Profile” deeplink (e.g. [https://cya.rxcx.au/pkEh](https://cya.rxcx.au/pkEh)) → Home shows with loading 15+ minutes. Expected: open to My Profile (member) or Member Registration (non-register).

**Issue exists?** **Yes** – partially fixed.
**Resolved?** **Partial.**

**Root cause (traced):**

Deeplink → `handleDynamicLink()` → `handleScreenRedirect()` → `handleProfileRedirect()` → for **non-registered** users → `handleRegistrationRedirect()`. Inside `handleRegistrationRedirect`, a loading dialog was opened with `openLoadingDialog(context)` and then dismissed with `Navigator.of(context).pop()` (wrong navigator – `showDialog` uses the root overlay). On error, no dismiss at all. This matches the same bug fixed in `common_registration.dart`.

**Registered + logged-in path:** No loading dialog; navigates directly to Profile tab (index 1) via `CustomWidgetExample.updateIndex(1)`. This path works correctly.

**Fix applied:**

In `handleRegistrationRedirect` (`wtlc/lib/common/rxp2appspecific.dart`), changed to:
- Dismiss loading via `Navigator.of(context, rootNavigator: true).pop()` (same fix as `common_registration.dart`).
- Wrapped download + push in `try/catch` so loading dialog is always closed on error.

**Relevant code:**

- **wtlc:** `lib/common/rxp2appspecific.dart` – `handleProfileRedirect()`, `handleRegistrationRedirect()` – deeplink Profile routing and registration HTML download.
- **wtlc:** `lib/custom-widget-tabs.widget.dart` – `initializeRbase()`, `handleDynamicDeeplink()`, `setupUniversalLinkHandler()`.
- **rxp2_rbase:** `lib/enhanced_deeplink.dart` – `handleIncomingURL`, `handleDeferredData`.

**Remaining risk:**

- Cold start: `handleProfileRedirect` calls `accessingPage()` and `isAppFeatureEnabled()` before checking registration state; these are local DB/file reads and should be fast, but a cold-start delay could still postpone navigation briefly.

---

## 6. [36026358] App installed not yet open – Deeplinks show “multiple times”

**Reported:** App not yet opened; open via deeplink → target page appears twice (e.g. About Us, Gift Shop, external URL, My Rewards).

**Issue exists?** **Yes** – fixed.
**Resolved?** **Yes.**

**Root cause (traced):**

In `initializeRbase()`, two listeners both call `handleDynamicDeeplink()` for the same URL on cold start:

1. `EnhancedDeeplink.instance.onIncomingURL.listen(...)` (STEP 3 – RBase SDK live listener)
2. `_manualDlChannel.setMethodCallHandler(...)` via `setupUniversalLinkHandler()` (STEP 4 – native iOS method channel)

On cold start both fire for the same URL within milliseconds → navigation triggered twice → target page appears twice. There was no deduplication guard. The existing `pendingLink` / `deferredData` if/else only prevents local-vs-server double processing; it does not protect against the STEP 3 + STEP 4 double-fire.

**Fix applied (`custom-widget-tabs.widget.dart`):**

Added a URL + timestamp deduplication guard at the top of `handleDynamicDeeplink()`:

- `_lastDeeplinkUrl` / `_lastDeeplinkTime` track the most recently processed URL.
- `_deeplinkDedupeWindow = Duration(seconds: 3)` – same URL arriving again within 3 s is skipped with a debug log.
- Transparent for distinct URLs or links arriving more than 3 seconds apart.

**Relevant code:**

- **wtlc:** `lib/custom-widget-tabs.widget.dart` – `handleDynamicDeeplink()` (deduplication guard), `initializeRbase()` (STEP 3 + STEP 4).
- **rxp2_rbase:** `lib/enhanced_deeplink.dart` – `handleIncomingURL`, `handleDeferredData`.

---

## 7. [36026490] After choose Interests – Command 160 not triggered, Home widgets empty

**Reported:** After registration and choosing interests, app lands on Profile but Command 160 does not run and Home lacks My Rewards, Giftshop, Games. After kill/relaunch, 160 runs and widgets appear.

**Issue exists?** **Yes** – fixed.
**Resolved?** **Yes.**

**Root cause (traced):**

`getOnlineAttendance160()` was commented out (`// await cmd.getOnlineAttendance160()`) in the success path of both:

- `memberregister.dart` – `registerAsGuest()` after errCode == ‘1’ (line 484)
- `commonregister.dart` – MEMBER registration success block (line 920)

Without command 160, the home ticket/comp tables are not populated, so My Rewards, Games, and Giftshop widgets show empty.

**Fix applied:**

Uncommented `await cmd.getOnlineAttendance160()` in both registration completion paths. Command 160 now runs immediately after successful registration before navigating to `BubblePage`, ensuring home widget data is available.

**Relevant code:**

- **wtlc:** `lib/registerpage/memberregister.dart` – `registerAsGuest()` success block.
- **wtlc:** `lib/registerpage/commonregister.dart` – MEMBER registration success block.
- **rxp2_comms:** `lib/commandcall/onlineattendance.dart` – `perform160Command()`.
---

## 8. [36026493] Giftshop – Double click opens multiple times; preview image bottom cut

**Reported:** (1) Giftshop list item double-tap opens HTML page multiple times; (2) same from Home Giftshop widget; (3) list preview image is cut at bottom.

**Issue exists?** **Partial** – double-tap already guarded; image cut needs device verification.
**Resolved?** **Partial.**

**Findings:**

- **Double-tap (1 + 2):** `TapDebouncer` is already applied in both locations:
  - `giftshop_page.dart` line 280: `_tapDebouncer.run(() => handleClickItem(...))`
  - `giftshopwidget.dart` line 246: `_tapDebouncer.run(() => _handleItemTap(...))`
  No code change needed; double-tap should already be suppressed.
- **Image cut (3):** `RewardCardHorizontal._buildImageSection` uses `AspectRatio(aspectRatio: 1.0)` inside a `SizedBox(height: Constant.homepageGiftShopCardHeight)`. If the constant is too small, the image panel is clipped. Needs visual verification on device; adjust `homepageGiftShopCardHeight` or card layout if cut is observed.

**Relevant code:**

- **wtlc:** `lib/app/presentation/facilities/giftshop_page.dart` – list item tap (TapDebouncer).
- **wtlc:** `lib/app/presentation/home/view/giftshopwidget.dart` – home widget tap (TapDebouncer).
- **wtlc:** `lib/new_ui/widgets/cards/reward_card.dart` – `RewardCardHorizontal._buildImageSection` – image aspect ratio and height.
---

## 9. [36026528] Home – My Rewards widget scrolls when scrolling up from “Good Times Good Mates”

**Reported:** On Home, when scrolling up from “Good Times | Good Mates”, My Rewards widget horizontally scrolls/swipes unintentionally.

**Issue exists?** **Yes** – fixed.
**Resolved?** **Yes.**

**Root cause (traced):**

All horizontal `ListView.builder` widgets (My Rewards, Games, Giftshop) used default scroll physics, which on iOS is `BouncingScrollPhysics`. The bounce momentum could intercept vertical drag gestures from the parent `ListView`, causing the horizontal list to scroll when the user intended a vertical page scroll.

**Fix applied:**

Added `physics: const ClampingScrollPhysics()` to every horizontal `ListView.builder` in:

- `myrewardswidget.dart` – `_buildHorizontalRewardsList()`, `_buildHorizontalGamesList()`, and both shimmer placeholder lists.
- `giftshopwidget.dart` – `_buildHorizontalList()` and shimmer placeholder list.

`ClampingScrollPhysics` matches the parent (which uses `ClampingScrollPhysics` via `AlwaysScrollableScrollPhysics(parent: ClampingScrollPhysics())`), preventing the bounce overshoot that was intercepting vertical gestures.

**Relevant code:**

- **wtlc:** `lib/app/presentation/home/view/myrewardswidget.dart` – `_buildHorizontalRewardsList`, `_buildHorizontalGamesList`, placeholders.
- **wtlc:** `lib/app/presentation/home/view/giftshopwidget.dart` – `_buildHorizontalList`, placeholder.
---

## 10. [36026940] Home – Widget background shadow vs mockup

**Reported:** My Rewards, Games, Giftshop widgets on Home lack the shadow shown in mockup.

**Issue exists?** **Unverified** – needs device comparison.
**Resolved?** **Partial.**

**Findings:**

`RewardCard` and `RewardCardHorizontal` already apply `boxShadow` in their `BoxDecoration`:

```dart
boxShadow: [
  BoxShadow(
    color: AppColors.cardShadow.withValues(alpha: 0.08),
    blurRadius: 10,
    offset: const Offset(0, 4),
  ),
],
```

If the mockup shows a heavier or more visible shadow, increase `alpha` (e.g. `0.15`) and/or `blurRadius`. Section-level containers (the `Padding`/`Visibility` wrappers in `home_page.dart`) have no shadow; add one if the mockup shows a section-card background.

**Action:** Verify on device. If shadow is too faint, adjust `alpha` in `AppColors.cardShadow` usage or add a section-level `BoxDecoration` with shadow in `home_page.dart`.

**Relevant code:**

- **wtlc:** `lib/new_ui/widgets/cards/reward_card.dart` – `_buildPanelStyle` and `_buildImageSection` `boxShadow`.
- **wtlc:** `lib/new_ui/theme/app_colors.dart` – `AppColors.cardShadow`.
---

## 11. [36026957] Notifications – “Clear All” as button

**Reported:** Notifications list shows “Clear All” as regular text; should look like a button.

**Issue exists?** **Yes** – fixed.
**Resolved?** **Yes.**

**Root cause (traced):**

`notifications_page.dart` used `TextButton.icon` for “Clear All”, which renders as plain text with no visible border or background – indistinguishable from a label.

**Fix applied (`notifications_page.dart`):**

Changed to `OutlinedButton.icon` with a visible border, padding, and rounded corners:

```dart
OutlinedButton.icon(
  onPressed: _clearAllNotifications,
  icon: Icon(Icons.clear_all, size: 18, color: AppColors.textSecondary),
  label: Text('Clear All', style: AppTypography.labelMedium.copyWith(color: AppColors.textSecondary)),
  style: OutlinedButton.styleFrom(
    side: BorderSide(color: AppColors.textSecondary),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  ),
);
```

**Relevant code:**

- **wtlc:** `lib/new_ui/pages/notifications_page.dart` – `_buildNotificationsList()` Clear All widget.
---

## 12. [36026965] More → Feedback – Loading long time

**Reported:** Member: More → Feedback → loading for a long time.

**Issue exists?** **Yes** – fixed.
**Resolved?** **Yes.**

**Root cause (traced):**

In `item_click.dart` FEEDBACK handler, `PopUpWidgets.showonlyLoadingDialog(context)` opens a dialog on the root overlay (via `showDialog`). The subsequent dismiss used:

```dart
if (Navigator.of(context).canPop()) { Navigator.of(context).pop(); }
```

Without `rootNavigator: true`, this popped the wrong navigator, leaving the loading dialog stuck on screen. Additionally, no `try/catch` meant that if `getClickItem()` threw, the dialog would never close.

**Fix applied (`item_click.dart` FEEDBACK handler):**

- Changed pop to `Navigator.of(context, rootNavigator: true).pop()` (same fix pattern as issues 5 and the common_registration.dart fix).
- Wrapped `getClickItem()` and the push in `try/catch`; catch block also closes the dialog.

**Relevant code:**

- **wtlc:** `lib/app/presentation/common/pages/item_click.dart` – `handleClickItem()` FEEDBACK branch.
---

## 13. [36027012] Giftshop comp expired – Shimmer long time; disappears only after pull-to-refresh

**Reported:** On Home with Giftshop widget, when Giftshop comp is expired, shimmer runs for a long time; after pull-to-refresh the widget disappears as expected.

**Issue exists?** **Yes** – fixed.
**Resolved?** **Yes.**

**Root cause (traced):**

Two separate bugs caused persistent shimmer:

1. **`giftshopwidget.dart`:** When `giftShopData` was empty after a DB check, the `build()` fell through to a `BlocConsumer` path that showed `_buildPlaceholder()` (shimmer) when `ItemBloc` was in `loading` state. If the BLoC was loading (from another parallel dispatch) or never transitioned, the shimmer stayed indefinitely.

2. **`myrewardswidget.dart`:** `getValue()` loaded reward data from DB and assigned `rewardData = data` but never called `setState()`. The widget never rebuilt to reflect the loaded data, so `rewardData.isEmpty` stayed true and `placeholder()` (shimmer) was shown forever. Also, `initState()` called `setState(() { getValue(); })` – `getValue()` is async so it ran after the setState, leaving data unset on first build.

**Fix applied:**

- **`giftshopwidget.dart`:** Simplified `build()` – show `_buildPlaceholder()` while `isLoading == true`, then `SizedBox.shrink()` if empty (expired), or show data section. No longer waits for BLoC state.
- **`myrewardswidget.dart`:** `getValue()` now calls `setState()` after setting `rewardData`. Removed the broken `setState(() { getValue(); })` anti-pattern from `initState()`; replaced with a direct `getValue()` call.

**Relevant code:**

- **wtlc:** `lib/app/presentation/home/view/giftshopwidget.dart` – `build()`, `getValue()`.
- **wtlc:** `lib/app/presentation/home/view/myrewardswidget.dart` – `getValue()`, `initState()`.
---

## Packages touched by these issues


| Package                | Relevance                                                                                                 |
| ---------------------- | --------------------------------------------------------------------------------------------------------- |
| **wtlc**               | UI for wallet, registration, profile, home, notifications, webview, share, deeplink handling, item click. |
| **rxp2_apple_passkit** | Add to Apple Wallet (pass addition); logo on pass is backend/template.                                    |
| **rxp2_common**        | DAF, registration, 160/online attendance usage.                                                           |
| **rxp2_comms**         | Device config/DAF update, getPasses, command 160, deviceconfigsetup.                                      |
| **rxp2_keychain**      | Not directly referenced in these issues.                                                                  |
| **rxp2_rbase**         | Deeplink handling, cold start, deferred link.                                                             |


---

## Next steps

1. **Verify on device:** Issues 8 (image cut), 10 (shadow) need visual confirmation on iOS.
2. **Regression test:** Post-registration flow (160 trigger → home widgets), Feedback loading dialog, Giftshop shimmer on expiry, Notifications Clear All appearance.
3. **Deeplink re-test:** Cold-start deeplinks, My Profile deeplink (non-registered), duplicate navigation.
4. **Partial issues:** 36026322 cold-start delay – monitor on device after fixes above.

