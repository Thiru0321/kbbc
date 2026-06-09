# Wallet Balance Type Mismatch Fix

**Date:** 2026-01-23  
**Component:** Wallet Balance (My Wallet)  
**File:** `wtlc/lib/profilescreen/pointbalance.dart`

## Problem

The app was crashing when loading wallet balances with this error:

```
Error in readJsonWithMasterData: type 'int' is not a subtype of type 'String'
```

### Root Cause

The wallet balance parsing had **two separate type mismatch issues**:

### Issue 1: Balance Field Type Mismatch
The `_formatBalance` method expected a `String?` parameter, but the backend API (command 725) was returning balance values as **integers** in some cases.

```dart
// BEFORE ❌
String _formatBalance(String? balance) {
  final doubleValue = double.tryParse(balance ?? '') ?? 0.0;
  ...
}
```

When the backend returned `"Bal": 2517` (int) instead of `"Bal": "2517"` (string), the type cast failed.

### Issue 2: ID Field Type Mismatch in Map Keys
The merge methods used `item['ID']` directly as Map keys, but IDs from the backend are **integers**, while Map keys need consistent types for lookup.

```dart
// BEFORE ❌
Map<String, Map<String, dynamic>> masterDataMap = {
  for (var item in masterData) item['ID']: item  // int key
};
final id = functionItem['ID'];  // int lookup
final masterItem = masterDataMap[id] ?? {};  // ❌ Type mismatch!
```

This caused: `type 'int' is not a subtype of type 'String'` at **line 271** in `_mergeFunctionWithMasterData`.

## Solution

Updated the code to handle **both String and numeric types** in multiple places:

### Fix 1: `_formatBalance` Method
Changed parameter type from `String?` to `dynamic` to handle both types:

```dart
// AFTER ✅
String _formatBalance(dynamic balance) {
  final formatter = NumberFormat("#,##0.##");
  // Handle both String and int/double types from backend
  double doubleValue = 0.0;
  if (balance is String) {
    doubleValue = double.tryParse(balance) ?? 0.0;
  } else if (balance is num) {
    doubleValue = balance.toDouble();
  }
  return formatter.format(doubleValue);
}
```

### Fix 2: Wallet Display Widget
Updated the `Text` widget to convert balance to string:

```dart
// BEFORE ❌
Text(item["Bal"] ?? "0")

// AFTER ✅
Text(item["Bal"]?.toString() ?? "0")
```

### Fix 3: Map Key Type Consistency
Convert IDs to strings for consistent Map key types:

```dart
// AFTER ✅
Map<String, Map<String, dynamic>> masterDataMap = {
  for (var item in masterData) item['ID'].toString(): item  // String key
};
final id = functionItem['ID'].toString();  // String lookup
final masterItem = masterDataMap[id] ?? {};  // ✅ Types match!
```

Applied to both `_mergeFunctionWithMasterData` and `_mergeMasterAndFunctionData` methods.

## Type Handling

The method now correctly handles:

| Input Type | Example | Processing |
|------------|---------|------------|
| `String` | `"2517"` | `double.tryParse()` |
| `int` | `2517` | `.toDouble()` |
| `double` | `2517.50` | `.toDouble()` |
| `null` | `null` | Defaults to `0.0` |

## Affected Code Paths

This fix impacts **three files**:

### 1. **`pointbalance.dart`** - `_formatBalance` method (lines 280-290)
   - Merges fresh API data (725 command) with master DB data
   - Formats balance with thousand separators
   - **Fix:** Changed parameter from `String?` to `dynamic`

### 2. **`wallet.dart`** - Balance display widget (line 114)
   - Displays individual wallet item balances
   - **Fix:** Changed `item["Bal"]` to `item["Bal"]?.toString()`

```dart
// BEFORE ❌
Text(item["Bal"] ?? "0")

// AFTER ✅
Text(item["Bal"]?.toString() ?? "0")
```

### 3. Used by both merge methods in `pointbalance.dart`:
   - **`_mergeFunctionWithMasterData`** (line 275)
   - **`_mergeMasterAndFunctionData`** (line 248)

## Testing

To verify the fix:

1. **Login to the app**
2. **Navigate to "My Wallet"** (bottom nav)
3. **Check wallet balance display**:
   - "Available Points" should show correct value
   - Wallet items (Loyalty Standard, Loyalty Bonus, etc.) should show balances
   - No crashes or errors in console

## Backend Data Structure

From the 725 command response, the balance can be in different formats:

```json
// Format 1: Integer (causing the error)
{"ID": "1", "Cap": "Loyalty Standard", "Bal": 2517}

// Format 2: String (was working)
{"ID": "1", "Cap": "Loyalty Standard", "Bal": "2517"}

// Format 3: Decimal
{"ID": "1", "Cap": "Loyalty Standard", "Bal": 2517.50}
```

The fix handles **all three formats** correctly.

## Benefits

✅ **Robust parsing** - Handles inconsistent backend data types  
✅ **No crashes** - Graceful fallback to 0.0 for invalid data  
✅ **Consistent display** - Formatted with comma separators (e.g., "2,517")  
✅ **Future-proof** - Works with any numeric type

## Related Issues

This fix also resolves a similar issue that might occur in:
- Tier data parsing (if balance fields are involved)
- Other numeric fields from the backend

## Related Files

- `wtlc/lib/profilescreen/pointbalance.dart` - Balance formatting logic
- `wtlc/lib/profilescreen/wallet.dart` - Balance display widget ⭐ **Critical fix here!**
- `wtlc/lib/profilescreen/patronwallet.dart` - Wallet expansion panel
- Backend: Command 725 (Get Wallet Data)
