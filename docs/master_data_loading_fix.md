# MASTER Data Loading Fix for Section Titles

**Date:** 2026-01-23  
**Status:** ✅ Fixed  
**Issue:** Section titles not displaying backend values
**Root Cause:** MASTER data not being loaded on home page

## Problem

Section titles ("MY REWARDS", "PLAY TO WIN", "GIFT SHOP") were hardcoded even though dynamic title loading was implemented. The `getItemTypeTitlefromMaster()` method queries the `ItemComp` database table for MASTER records, but **MASTER data was never being loaded** on the new home page.

## Root Cause Analysis

### How Section Titles Work

1. Backend sends MASTER data via command 502 with `ITEM_MASTER` (0x63)
2. Data is saved to `ItemComp` table with `appItemType = 'MASTER'`
3. UI calls `getItemTypeTitlefromMaster(sysID, actionDescription, defaultText)`
4. Method queries database for MASTER records matching `itemActionDescription`
5. Returns `title` field, or falls back to `defaultText`

### The Missing Piece

**Old tab-based navigation (`custom-widget-tabs.widget.dart`):**
```dart
// Lines 750-758
if ((await Common.itemCompTable.getItemCompDataforItemType(
        Constant.systemID, Item.getItemText(ITEM_MASTER)))
    .isEmpty) {
  if (!mounted) return;
  context
      .read<ItemBloc>()
      .add(ItemFetched(ITEM_MASTER, await itemfor502()));
  await Future.delayed(Duration.zero);
}
```

**New home page (`home_page.dart`):**
- ❌ **Did NOT load MASTER data**
- Only loaded item content (MYOFFERS, GIFTSHOP, etc.)
- Section titles fell back to hardcoded strings

## Solution

### 1. Added `_loadMasterData()` Method

```dart
/// Load MASTER data for section titles if not already loaded
Future<void> _loadMasterData() async {
  try {
    final masterData = await Common.itemCompTable.getItemCompDataforItemType(
        Constant.systemID, Item.getItemText(ITEM_MASTER));
    
    if (masterData.isEmpty) {
      debugPrint('📋 MASTER data not found in DB, fetching from server...');
      if (!mounted) return;
      
      final isInternetConnected = await RXCommon.isInternetConnected();
      if (isInternetConnected) {
        context.read<ItemBloc>().add(ItemFetched(ITEM_MASTER, await item()));
        debugPrint('✅ MASTER data fetch initiated');
      } else {
        debugPrint('❌ No internet connection, cannot fetch MASTER data');
      }
    } else {
      debugPrint('✅ MASTER data already loaded (${masterData.length} records)');
    }
  } catch (e) {
    debugPrint('❌ Error loading MASTER data: $e');
  }
}
```

### 2. Called in `initState()`

```dart
@override
void initState() {
  super.initState();
  // ... existing code ...
  
  // Load MASTER data for section titles
  _loadMasterData();
  // Load categories based on favorites
  _loadCategories();
  // Load unread notification count
  _loadUnreadNotificationCount();
}
```

### 3. Called in `_onRefresh()`

```dart
Future<void> _onRefresh() async {
  try {
    // ... existing refresh logic ...
    
    // Ensure MASTER data is loaded (for section titles)
    await _loadMasterData();
    
    // Refresh offers/rewards
    setState(() {
      getMyOffer(ITEM_MYOFFERS);
    });
  } catch (e) {
    debugPrint('Error refreshing home page: $e');
  }
}
```

## Debug Logging

Added emoji-prefixed logs for easy tracking:

- `📋 MASTER data not found in DB, fetching from server...` - DB check failed, initiating fetch
- `✅ MASTER data fetch initiated` - ItemBloc dispatch successful
- `✅ MASTER data already loaded (X records)` - DB already populated
- `❌ No internet connection, cannot fetch MASTER data` - Offline state
- `❌ Error loading MASTER data: <error>` - Exception occurred

## Backend Configuration

### Command 502 Request
```xml
<D8>RXMEMBER|MASTER||396106|SOCIAL|</D8>
```

### Expected Response
```xml
<Response>
  <F2>
    MYOFFERS|MY REWARDS~
    PLAYTOWIN|PLAY TO WIN~
    GIFTSHOP|GIFT SHOP
  </F2>
</Response>
```

### Database Storage

Records saved to `ItemComp` table:
- `appItemType`: `'MASTER'`
- `itemActionDescription`: `'MYOFFERS'`, `'PLAYTOWIN'`, `'GIFTSHOP'`
- `title`: `'MY REWARDS'`, `'PLAY TO WIN'`, `'GIFT SHOP'`

## Testing Steps

1. **Clear MASTER data:**
   ```dart
   await Common.itemCompTable.deleteItemCompItemTypeData(
       Constant.systemID, Item.getItemText(ITEM_MASTER));
   ```

2. **Restart app and check logs:**
   - Should see: `📋 MASTER data not found in DB, fetching from server...`
   - Should see: `✅ MASTER data fetch initiated`

3. **Verify section titles update:**
   - Backend titles should appear (if configured)
   - Otherwise hardcoded fallbacks shown

4. **Test offline scenario:**
   - Disable internet
   - Restart app
   - Should see: `❌ No internet connection, cannot fetch MASTER data`
   - Fallback titles should appear

5. **Test pull-to-refresh:**
   - Change backend MASTER data
   - Pull to refresh home page
   - New titles should appear (after fetching completes)

## Related Files

- **Fixed:** `/Users/vish/Documents/Experiments/Clubapp/wtlc/lib/app/presentation/home/view/home_page.dart`
- **Reference:** `/Users/vish/Documents/Experiments/Clubapp/wtlc/lib/custom-widget-tabs.widget.dart:750-758`
- **DB Method:** `/Users/vish/Documents/Experiments/Clubapp/rxp2_comms/lib/database/tables/itemcomptable.dart:6-28`
- **UI Widgets:** `myrewardswidget.dart`, `giftshopwidget.dart`

## Benefits

1. **Section titles now dynamic** - Backend can update without app release
2. **Consistent with old navigation** - Same MASTER data loading logic
3. **Proper fallback handling** - Graceful degradation if server unavailable
4. **Debug visibility** - Clear logs for troubleshooting

## Next Steps

User needs to:
1. **Restart the app** (full restart, not hot reload)
2. **Check debug console** for MASTER data logs
3. **Share logs** if section titles still not appearing
4. **Verify backend** has MASTER configuration set up correctly
