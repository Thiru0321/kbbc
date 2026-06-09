# Footer Text vs Section Title - Important Distinction

**Date:** 2026-01-23

## Two Different Title Systems

### 1. Footer Navbar Labels (Dynamic)

**Purpose:** Labels for the bottom navigation bar  
**Source:** `getFooterText(index)` → `getItemTypeTitlefromMaster()` → MASTER data  
**Location:** `/Users/vish/Documents/Experiments/Clubapp/wtlc/lib/common/rxp2appspecific.dart:1198`

```dart
static Future<String> getFooterText(int footerIndex) async {
  String myOffersItemText = Item.getItemText(ITEM_MYOFFERS);
  String promotionsItemText = Item.getItemText(ITEM_PROMOTION);
  String moreItemText = Item.getItemText(ITEM_MOREMENU);

  String title = '';

  if (footerIndex == 0) {
    title = Strings.footerTextIndex0;  // "Home"
  } else if (footerIndex == 1) {
    title = await Common.itemCompTable.getItemTypeTitlefromMaster(
        Constant.systemID, promotionsItemText, Strings.footerTextIndex1);
  } else if (footerIndex == 2) {
    // Queries MASTER data for MYOFFERS title
    title = await Common.itemCompTable.getItemTypeTitlefromMaster(
        Constant.systemID, myOffersItemText, Strings.footerTextIndex2);
    // Returns backend title OR falls back to "My Wallet"
  } else if (footerIndex == 3) {
    title = Strings.footerTextIndex3;  // "Profile"
  } else if (footerIndex == 4) {
    title = await Common.itemCompTable.getItemTypeTitlefromMaster(
        Constant.systemID, moreItemText, Strings.footerTextIndex4);
  }

  return title;
}
```

**Default Values (Fallbacks):**
```dart
static String footerTextIndex0 = 'Home';
static String footerTextIndex1 = "What's On";
static String footerTextIndex2 = 'My Wallet';  // ⚠️ For NAVBAR, not home page!
static String footerTextIndex3 = 'Profile';
static String footerTextIndex4 = 'MORE';
```

### 2. Home Page Section Titles (Static)

**Purpose:** Titles for content sections on the home page  
**Source:** Static string constants  
**Location:** `/Users/vish/Documents/Experiments/Clubapp/wtlc/lib/app/constant/strings.dart`

```dart
static const String titleMyRewards = "My Rewards";
static const String titlePlayToWin = "Play to Win";
static const String titlegiftshop = "Gift Shop";
```

**Usage in home_page.dart:**
```dart
// My Rewards section
MyRewardsWidget(ITEM_MYOFFERS, Strings.titleMyRewards)

// Play to Win section
MyRewardsWidget(ITEM_MYOFFERS, Strings.titlePlayToWin.toUpperCase())
```

## Why Two Different Systems?

### Footer Navbar Labels (Dynamic)
- **Need backend control:** Different venues may want different navbar labels
- **Uses MASTER data:** Backend can configure per venue
- **Example:** Some venues call it "My Wallet", others "My Rewards"

### Home Page Section Titles (Static)
- **Need consistency:** Section titles should be predictable
- **Simple implementation:** No async calls, no loading states
- **Exception:** GiftShop uses dynamic title via `DAF_RXGIFTSHOP` because it's venue-specific

## The Bug in Commit bbf8710

Commit `bbf8710` had this in `home_page.dart`:
```dart
// WRONG ❌
MyRewardsWidget(ITEM_MYOFFERS, Strings.footerTextIndex2.toUpperCase())
```

**Why this is wrong:**
1. `Strings.footerTextIndex2` = `"My Wallet"` (default for navbar)
2. Section title should be `"My Rewards"` (static)
3. **Mixing two different systems** → navbar label used for section title

**The confusion:** Someone thought since `getFooterText(2)` can return dynamic titles, they should use `footerTextIndex2` directly. But:
- `footerTextIndex2` is just the **fallback default** for the navbar
- Home page should use `titleMyRewards` (separate constant)

## Correct Implementation

### Footer Navbar (in bottom_nav_bar.dart or similar)
```dart
// Dynamically load navbar labels
final label2 = await RXP2AppSpecific.getFooterText(2);
// Returns: backend title OR "My Wallet" fallback
```

### Home Page Section (in home_page.dart)
```dart
// Use static section title
MyRewardsWidget(ITEM_MYOFFERS, Strings.titleMyRewards)
// Always displays: "My Rewards"
```

## Summary

| Feature | Footer Navbar | Home Page Section |
|---------|--------------|-------------------|
| **Purpose** | Navigation labels | Content section headers |
| **Data Source** | MASTER data (backend) | Static strings |
| **Method** | `getFooterText()` → `getItemTypeTitlefromMaster()` | Direct string constant |
| **Constant** | `Strings.footerTextIndex2` ("My Wallet") | `Strings.titleMyRewards` ("My Rewards") |
| **Dynamic?** | ✅ Yes (venue-specific) | ❌ No (app-wide) |
| **Loading** | Async, from database | Immediate, no async |

## Key Takeaway

**Never use `footerTextIndexN` for home page sections!**  
They are for navbar labels only and have different default values.
