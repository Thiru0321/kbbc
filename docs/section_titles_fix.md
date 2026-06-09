# Section Titles Fix - Reverting to Working Implementation

**Date:** 2026-01-23  
**Status:** ✅ Fixed  
**Issue:** Section titles not showing except for Gift Shop

## Problem

After pulling from remote and popping stash, section titles for "My Rewards" and "Play to Win" were not displaying correctly. Only "Gift Shop" was showing its title.

## Root Cause

The home page was passing the **WRONG string constant** for "My Rewards":
- ❌ **Using:** `Strings.footerTextIndex2` = `"My Wallet"`
- ✅ **Should be:** `Strings.titleMyRewards` = `"My Rewards"`

Additionally, `myrewardswidget.dart` was incorrectly modified to use `FutureBuilder` with backend feature values instead of the simple `widget.compType` display that was working.

## Investigation

### Remote Commit Analysis

Checked commit `c1fcf44` (origin/wtlc-app) and `bbf8710` to see how titles were working:

**home_page.dart (remote version):**
```dart
// My Rewards section
MyRewardsWidget(ITEM_MYOFFERS, Strings.titleMyRewards)

// Play to Win section  
MyRewardsWidget(ITEM_MYOFFERS, Strings.titlePlayToWin.toUpperCase())

// Gift Shop section
GiftshopHomeWidget(ITEM_GIFTSHOP)
```

**myrewardswidget.dart (remote version):**
```dart
// Section title
Padding(
  padding: EdgeInsets.only(bottom: 12.w),
  child: Text(
    widget.compType,  // ✅ Simple direct display
    style: AppTypography.sectionTitle,
  ),
),
```

**giftshopwidget.dart (remote version):**
```dart
// Section title
Padding(
  padding: EdgeInsets.only(bottom: 12.w),
  child: FutureBuilder<String>(
    future: RXP2AppSpecific.isAppFeatureValue(
        DeviceAppFeatures.DAF_RXGIFTSHOP),
    builder: (context, snapshot) {
      return Text(
        (snapshot.data ?? Strings.titlegiftshop).toUpperCase(),
        style: AppTypography.sectionTitle,
      );
    },
  ),
),
```

## Solution

### 1. Fixed home_page.dart

**Changed:**
```dart
// BEFORE (WRONG) ❌
MyRewardsWidget(
    ITEM_MYOFFERS,
    Strings.footerTextIndex2.toUpperCase())  // "MY WALLET"

// AFTER (CORRECT) ✅
MyRewardsWidget(
    ITEM_MYOFFERS,
    Strings.titleMyRewards.toUpperCase())  // "MY REWARDS"
```

### 2. Reverted myrewardswidget.dart

**Changed:**
```dart
// BEFORE (WRONG) ❌
child: FutureBuilder<String>(
  future: RXP2AppSpecific.isAppFeatureValue(
      DeviceAppFeatures.DAF_RXMYWALLET),
  builder: (context, snapshot) {
    return Text(
      (snapshot.data ?? widget.compType).toUpperCase(),
      style: AppTypography.sectionTitle,
    );
  },
),

// AFTER (CORRECT) ✅
child: Text(
  widget.compType,
  style: AppTypography.sectionTitle,
),
```

### 3. GiftShop Already Correct

GiftShop was already using the correct implementation with `DAF_RXGIFTSHOP` and `FutureBuilder`, which is why it was working.

## Architecture

### Title Display Mechanism

**Two Different Approaches:**

1. **MyRewards & PlayToWin (Static Titles):**
   - Title passed as string parameter (`compType`) from `home_page.dart`
   - Widget displays it directly with `Text(widget.compType)`
   - Source: `Strings.titleMyRewards` and `Strings.titlePlayToWin` constants

2. **GiftShop (Dynamic Title from Backend):**
   - No title parameter passed to widget
   - Widget uses `FutureBuilder` to fetch from `DAF_RXGIFTSHOP` feature
   - Falls back to `Strings.titlegiftshop` if backend value not available

### Why Two Different Approaches?

- **GiftShop:** Uses backend configuration because it can be customized per venue
- **MyRewards/PlayToWin:** Use static strings for consistency and simplicity

## String Constants

**Location:** `wtlc/lib/app/constant/strings.dart`

```dart
// Footer navigation (navbar)
static String footerTextIndex2 = 'My Wallet';  // ❌ Not for home page sections!

// Home page section titles
static const String titleMyRewards = "My Rewards";   // ✅ Correct for My Rewards
static const String titlePlayToWin = "Play to Win";  // ✅ Correct for Play to Win
static const String titlegiftshop = "Gift Shop";     // ✅ Fallback for Gift Shop
```

## Files Modified

1. **`wtlc/lib/app/presentation/home/view/home_page.dart`**
   - Fixed: Changed `Strings.footerTextIndex2` → `Strings.titleMyRewards`

2. **`wtlc/lib/app/presentation/home/view/myrewardswidget.dart`**
   - Reverted: Removed `FutureBuilder` logic, back to simple `Text(widget.compType)`

3. **`wtlc/lib/app/presentation/home/view/giftshopwidget.dart`**
   - No changes needed (already correct)

## Testing

✅ **Expected Results:**
- "MY REWARDS" section title shows above rewards/offers
- "PLAY TO WIN" section title shows above games
- "GIFT SHOP" section title shows above gift shop items

## Lessons Learned

1. **Don't over-engineer:** The simple `widget.compType` approach was working fine
2. **Check git history:** Looking at remote commits showed the working implementation
3. **String constants matter:** Using the wrong constant (`footerTextIndex2` vs `titleMyRewards`) caused the issue
4. **Backend dynamic titles are OPTIONAL:** Not all sections need backend-driven titles

## Previous Incorrect Approach

I initially tried to:
1. Load `ITEM_MASTER` data for section titles
2. Use `getItemTypeTitlefromMaster()` to query from database
3. Use `FutureBuilder` with feature values like `DAF_RXMYWALLET`

**This was unnecessary** because:
- MyRewards/PlayToWin use simple static strings
- Only GiftShop uses backend dynamic titles
- The working implementation was already in the codebase
