# Dynamic Section Titles from MASTER Data

**Date:** 2026-01-23  
**Status:** ✅ Implemented  
**Feature:** Section titles loaded dynamically from backend MASTER configuration

## Overview

Home page section titles ("My Rewards" and "Play to Win") are now loaded dynamically from MASTER data at runtime, matching the mechanism used for footer navbar labels. This allows the backend to configure section titles per venue without app updates.

## Implementation

### State Variables

```dart
// Dynamic section titles loaded from MASTER data
String _myRewardsTitle = Strings.titleMyRewards;  // Default: "My Rewards"
String _playToWinTitle = Strings.titlePlayToWin;  // Default: "Play to Win"
```

### Loading Method

```dart
/// Load section titles from MASTER data (same mechanism as footer navbar)
Future<void> _loadSectionTitles() async {
  try {
    String myOffersItemText = Item.getItemText(ITEM_MYOFFERS);
    
    // Load My Rewards title from MASTER data
    String myRewardsTitle = await Common.itemCompTable.getItemTypeTitlefromMaster(
        Constant.systemID, myOffersItemText, Strings.titleMyRewards);
    
    // Load Play to Win title from MASTER data
    String playToWinTitle = await Common.itemCompTable.getItemTypeTitlefromMaster(
        Constant.systemID, myOffersItemText, Strings.titlePlayToWin);
    
    if (mounted) {
      setState(() {
        _myRewardsTitle = myRewardsTitle;
        _playToWinTitle = playToWinTitle;
      });
    }
    
    debugPrint('✅ Section titles loaded: My Rewards="$myRewardsTitle", Play to Win="$playToWinTitle"');
  } catch (e) {
    debugPrint('❌ Error loading section titles: $e');
  }
}
```

### Initialization

**In `initState()`:**
```dart
// Load section titles from MASTER data
_loadSectionTitles();
```

**In `_onRefresh()`:**
```dart
// Refresh section titles
await _loadSectionTitles();
```

### Usage in UI

**Before (Static):**
```dart
MyRewardsWidget(ITEM_MYOFFERS, Strings.titleMyRewards.toUpperCase())
MyRewardsWidget(ITEM_MYOFFERS, Strings.titlePlayToWin.toUpperCase())
```

**After (Dynamic):**
```dart
MyRewardsWidget(ITEM_MYOFFERS, _myRewardsTitle.toUpperCase())
MyRewardsWidget(ITEM_MYOFFERS, _playToWinTitle.toUpperCase())
```

## Data Flow

```
App Startup
  ↓
_loadSectionTitles() called
  ↓
getItemTypeTitlefromMaster(ITEM_MYOFFERS)
  ↓
Query ItemComp table for MASTER records
  ↓
Return title OR fallback to default string
  ↓
setState() updates _myRewardsTitle & _playToWinTitle
  ↓
UI rebuilds with new titles
```

## Backend Configuration

### MASTER Data Structure

The backend should return MASTER data via command 502 with records like:

| Field | Value | Description |
|---|---|---|
| `appItemType` | `MASTER` | Indicates configuration data |
| `itemActionDescription` | `MYOFFERS` | Key to match against |
| `title` | `My Rewards` | The custom title to display |

### Example Backend Response

```xml
<D8>RXMEMBER|MASTER||396106|SOCIAL|</D8>
<F2>MYOFFERS|My Rewards~PLAYTOWIN|Play to Win~GIFTSHOP|Gift Shop</F2>
```

This data gets parsed and stored in the `ItemComp` database table with:
- `appItemType = 'MASTER'`
- `itemActionDescription = 'MYOFFERS'`
- `title = 'My Rewards'`

## Fallback Mechanism

If MASTER data is not available or empty:
- `_myRewardsTitle` defaults to `Strings.titleMyRewards` = `"My Rewards"`
- `_playToWinTitle` defaults to `Strings.titlePlayToWin` = `"Play to Win"`

The `getItemTypeTitlefromMaster()` method automatically provides fallback:
```dart
title = await Common.itemCompTable.getItemTypeTitlefromMaster(
    Constant.systemID, 
    myOffersItemText, 
    Strings.titleMyRewards  // ← Fallback if MASTER data not found
);
```

## Consistency with Footer Navbar

This implementation now matches exactly how footer navbar labels work:

| Component | Method | Key | Fallback |
|-----------|--------|-----|----------|
| **Footer Navbar** | `getFooterText(2)` | `MYOFFERS` | `Strings.footerTextIndex2` ("My Wallet") |
| **Home Section** | `_loadSectionTitles()` | `MYOFFERS` | `Strings.titleMyRewards` ("My Rewards") |

Both use the same backend MASTER data key (`MYOFFERS`), but have different fallback defaults because they serve different purposes.

## Debug Logging

Added logging for troubleshooting:

```
✅ Section titles loaded: My Rewards="My Rewards", Play to Win="Play to Win"
```

Or on error:
```
❌ Error loading section titles: <error>
```

## Benefits

1. **Backend Control:** Marketing team can customize section titles per venue
2. **Consistency:** Same mechanism as footer navbar labels
3. **No App Updates:** Title changes don't require new app release
4. **Graceful Fallback:** Always shows sensible defaults if backend unavailable
5. **Localization Ready:** Backend can return different titles based on language/region

## Testing

### Test Dynamic Loading

1. **Configure backend MASTER data:**
   - Set `MYOFFERS` title to custom value (e.g., "Club Rewards")

2. **Restart app:**
   - Section should show custom title

3. **Pull to refresh:**
   - Updated titles should appear

### Test Fallback

1. **Clear MASTER data from database:**
   ```dart
   await Common.itemCompTable.deleteItemCompItemTypeData(
       Constant.systemID, Item.getItemText(ITEM_MASTER));
   ```

2. **Restart app:**
   - Should show default titles: "MY REWARDS", "PLAY TO WIN"

3. **Check logs:**
   - Should see: `✅ Section titles loaded: My Rewards="My Rewards", Play to Win="Play to Win"`

## Files Modified

1. **`wtlc/lib/app/presentation/home/view/home_page.dart`**
   - Added state variables: `_myRewardsTitle`, `_playToWinTitle`
   - Added method: `_loadSectionTitles()`
   - Called in: `initState()`, `_onRefresh()`
   - Updated `MyRewardsWidget` calls to use dynamic titles

## Related Files

- **MASTER data loading:** `rxp2_comms/lib/commandcall/itemdatasource.dart`
- **Database query:** `rxp2_comms/lib/database/tables/itemcomptable.dart`
- **Footer navbar logic:** `wtlc/lib/common/rxp2appspecific.dart:1198` (`getFooterText()`)
- **Old tab navigation:** `wtlc/lib/custom-widget-tabs.widget.dart:214` (`setFooterText()`)

## Migration from Static

**Before:** Section titles were hardcoded strings passed directly
**After:** Section titles are loaded from MASTER data at runtime with fallbacks

This maintains backward compatibility (fallbacks to original strings) while enabling backend customization.
