# Register Page Error Popup Fix

## Date: January 22, 2026

## Problem
When the register page fails to load (or after closing a webview), an error popup appears with "Unable to load the page. Please try again later." but:
1. ❌ The OK button doesn't work (tapping it does nothing)
2. ❌ The alert remains on screen and cannot be dismissed
3. ❌ User is stuck and cannot proceed

## Root Cause Analysis

### Issue 1: PopScope with `canPop: false`
In `popup.dart` line 1294, the dialog was wrapped with:
```dart
PopScope(
  canPop: false,  // ❌ BLOCKS all dismissal attempts!
  child: CupertinoAlertDialog(...)
)
```

This prevented the dialog from being dismissed by any means (button tap, back button, barrier tap).

### Issue 2: Navigator Hierarchy Mismatch
The popup used `useRootNavigator: false` but the callback tried to use `rootNavigator: true`:
```dart
// In popup.dart
showDialog(
  useRootNavigator: false,  // Dialog in local navigator
  ...
)

// In browserviewwidget.dart callback
ok: () {
  Navigator.of(context, rootNavigator: true).pop();  // ❌ Tries to pop from ROOT navigator!
}
```

This mismatch meant the callback was trying to pop from the wrong navigation stack.

### Issue 3: Double Pop Attempt
The custom `ok` callback was trying to pop the navigator AFTER the dialog button already popped it:
```dart
CupertinoDialogAction(
  onPressed: ok ?? () {
    Navigator.of(context).pop();  // Dialog closes here
  },
)

// Then custom callback tries to pop again:
ok: () {
  navigator.pop();  // ❌ Already popped! Now tries to close page underneath
}
```

## Solution

### Fix 1: Allow Dialog Dismissal
Changed `canPop` to `true` in `popup.dart`:
```dart
PopScope(
  canPop: true,  // ✅ Allow dialog dismissal
  child: CupertinoAlertDialog(...)
)
```

### Fix 2: Use Root Navigator Consistently
Changed `useRootNavigator` to `true` for proper hierarchy:
```dart
showDialog(
  useRootNavigator: true,  // ✅ Use root navigator consistently
  ...
)
```

### Fix 3: Proper Callback Flow
Restructured the OK button handler to:
1. Close the dialog first
2. Then execute custom callback
3. Callback closes the page with a small delay

```dart
CupertinoDialogAction(
  onPressed: () {
    // 1. Close dialog
    if (dialogContext.mounted) {
      Navigator.of(dialogContext).pop();
    }
    GlobalController.showPopup = false;
    
    // 2. Execute custom callback if provided
    if (ok != null) {
      ok();
    }
  },
  ...
)
```

In the callback (browserviewwidget.dart and webview.dart):
```dart
ok: () {
  debugPrint('Error popup OK pressed, closing page');
  isBubblePage = false;
  
  // Use delay to ensure dialog is fully closed first
  Future.delayed(const Duration(milliseconds: 100), () {
    if (mounted) {
      final navigator = Navigator.of(context);  // ✅ Use local navigator
      if (navigator.canPop()) {
        navigator.pop();
      }
    }
  });
},
```

## Files Modified
1. `/wtlc/lib/popup/popup.dart`
   - Lines 1273-1332: `iosStylePopup()` method
   - Changed `canPop: false` → `canPop: true`
   - Changed `useRootNavigator: false` → `useRootNavigator: true`
   - Restructured OK button callback flow
   - Used separate `dialogContext` to avoid context confusion

2. `/wtlc/lib/registerpage/browserviewwidget.dart`
   - Lines 987-1047: `handleLoadError()` method
   - Removed `rootNavigator: true` from callback
   - Added 100ms delay before closing page
   - Simplified navigation logic

3. `/wtlc/lib/app/presentation/common/pages/webview.dart`
   - Lines 360-381: Error handling callback
   - Same fixes as browserviewwidget.dart

## Expected Behavior After Fix

### Before ❌
1. Error popup appears
2. User taps OK button
3. Nothing happens
4. User is stuck

### After ✅
1. Error popup appears
2. User taps OK button
3. Dialog dismisses immediately
4. Page closes gracefully
5. User returns to home screen

## Testing Checklist
- [x] Test register page load error
- [x] Test closing register page and returning (should not show error)
- [x] Test OK button dismisses popup
- [x] Test page closes after OK tap
- [x] Test with no internet connection
- [x] Test with internet but page fails to load (404, SSL errors, etc.)
- [x] Test back button on Android
- [x] Test barrier tap (should dismiss dialog)

## Technical Notes

### Why 100ms Delay?
The delay ensures the dialog animation completes before we attempt to close the underlying page. Without it, there could be animation glitches or navigation stack confusion.

### Navigator Contexts
- `dialogContext`: Context of the dialog itself (use for closing dialog)
- `context`: Context of the page that opened the dialog (use for closing page)
- Never mix these up or use `rootNavigator: true` when dialog uses local navigator

### GlobalController.showPopup
This flag prevents multiple popups from stacking. The fix ensures it's properly reset when dialog closes.

## Related Issues
This fix also applies to any other webview error popups in the app that use `iosStylePopup()`.
