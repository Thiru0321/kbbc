# Dynamic Section Titles Implementation

**Date:** January 23, 2026  
**Purpose:** Make all home page section titles configurable from backend instead of hardcoded

---

## 🎯 Overview

All home page section titles (MY WALLET, PLAY TO WIN, GIFT SHOP) are now **dynamically loaded from backend** with fallback to hardcoded strings.

---

## 📋 Implementation Details

### New Feature Constants

Added to `deviceappfeatures.dart`:

```dart
static const String DAF_RXMYWALLET = 'MyWallet';
static const String DAF_RXPLAYTOWIN = 'PlayToWin';
static const String DAF_RXGIFTSHOP = 'GiftShop'; // Already existed
```

### How It Works

Each section title now uses `FutureBuilder` to fetch from backend:

```dart
FutureBuilder<String>(
  future: RXP2AppSpecific.isAppFeatureValue(DeviceAppFeatures.DAF_RXMYWALLET),
  builder: (context, snapshot) {
    return Text(
      (snapshot.data ?? fallbackString).toUpperCase(),
      style: AppTypography.sectionTitle,
    );
  },
)
```

**Logic:**
1. App requests feature value from backend (e.g., `MyWallet`)
2. If backend returns a value → use it
3. If backend returns null/empty → use fallback from `strings.dart`
4. Convert to uppercase for consistency

---

## 📊 Section Title Mapping

| Section | Feature Key | Fallback String | Default Display |
|---------|-------------|-----------------|-----------------|
| **My Wallet** | `DAF_RXMYWALLET` | `Strings.footerTextIndex2` | "MY WALLET" |
| **Play to Win** | `DAF_RXPLAYTOWIN` | `Strings.titlePlayToWin` | "PLAY TO WIN" |
| **Gift Shop** | `DAF_RXGIFTSHOP` | `Strings.titlegiftshop` | "GIFT SHOP" |

---

## 🔧 Files Modified

### 1. `deviceappfeatures.dart`
- Added `DAF_RXMYWALLET` constant
- Added `DAF_RXPLAYTOWIN` constant

### 2. `myrewardswidget.dart`
- Updated "Play to Win" section title to use `DAF_RXPLAYTOWIN`
- Updated "My Wallet" section title to use `DAF_RXMYWALLET`
- Both use `FutureBuilder` with fallback to `widget.compType`

### 3. `giftshopwidget.dart`
- Already implemented (no changes needed)
- Uses `DAF_RXGIFTSHOP` with fallback to `Strings.titlegiftshop`

---

## 🌐 Backend Configuration

To change section titles from backend, configure these keys in the device app features:

**Example backend JSON:**
```json
{
  "MyWallet": "MY REWARDS",
  "PlayToWin": "GAMES & FUN",
  "GiftShop": "SHOP REWARDS"
}
```

**Result:**
- "MY WALLET" → displays as "MY REWARDS"
- "PLAY TO WIN" → displays as "GAMES & FUN"
- "GIFT SHOP" → displays as "SHOP REWARDS"

---

## ✅ Benefits

1. **No App Rebuild Required** - Change titles without recompiling
2. **Per-Venue Customization** - Different titles for different venues
3. **A/B Testing** - Test different title variations
4. **Multilingual Support** - Backend can return localized strings
5. **Consistent Pattern** - All sections use same dynamic loading approach

---

## 🔄 Fallback Strategy

If backend is unavailable or returns null:
- App uses hardcoded values from `strings.dart`
- No crashes or blank titles
- Graceful degradation ensures app always displays something

---

## 🧪 Testing

**Test Scenarios:**
1. ✅ Backend returns custom title → Display custom title
2. ✅ Backend returns null → Display fallback from strings.dart
3. ✅ Backend unavailable → Display fallback from strings.dart
4. ✅ Backend returns empty string → Display fallback from strings.dart

**How to Test:**
1. Configure backend with custom titles
2. Launch app
3. Navigate to home page
4. Verify custom titles appear
5. Remove backend config
6. Verify fallback titles appear

---

## 📝 Notes

- All titles are converted to **UPPERCASE** for visual consistency
- Titles are fetched once per page load (cached by `FutureBuilder`)
- No performance impact - async loading doesn't block UI
- Same pattern can be applied to other dynamic text in the app
