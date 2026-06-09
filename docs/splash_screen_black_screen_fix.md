# Splash Screen Black Screen Fix

**Date:** 2026-01-23  
**Component:** App Launch / Splash Screen  
**File:** `wtlc/lib/push/rxp2app.dart`

## Problem

When launching the app, users were seeing a **black screen** instead of the splash screen:

1. Native splash shows briefly (< 500ms)
2. **Black screen appears** during Flutter initialization
3. App navigates away too quickly (400ms delay)

This created a poor user experience with an unprofessional black flash.

## Root Cause

The `Splash` widget had two issues:

### Issue 1: Too Short Display Time
```dart
// BEFORE ❌
await Future.delayed(const Duration(milliseconds: 400));  // Too short!
```

400ms was not enough time for users to see the splash screen properly.

### Issue 2: No Scaffold Background
```dart
// BEFORE ❌
return Container(
  decoration: BoxDecoration(
    color: AppColors.background,
    image: splashPath != null ? ... : null,
  ),
);
```

Using a bare `Container` without a `Scaffold` can cause white/black flashes during transitions.

## Solution

### Fix 1: Increased Minimum Display Time

```dart
// AFTER ✅
await Future.delayed(const Duration(milliseconds: 1500));  // 1.5 seconds minimum
```

This ensures users see the splash screen long enough to recognize the brand.

### Fix 2: Added Scaffold with Solid Background

```dart
// AFTER ✅
return Scaffold(
  backgroundColor: AppColors.background,  // Solid color (no flash)
  body: Container(
    decoration: BoxDecoration(
      color: AppColors.background,
      image: splashPath != null
          ? DecorationImage(
              image: AssetImage(splashPath),
              fit: BoxFit.cover,
            )
          : null,
    ),
    // Optional: Show logo if no splash image
    child: splashPath == null && AppColors.logoPath != null
        ? Center(
            child: Image.asset(
              AppColors.logoPath!,
              width: 200,
              height: 200,
              fit: BoxFit.contain,
            ),
          )
        : null,
  ),
);
```

### Benefits

✅ **No black screen** - Solid background color prevents flashes  
✅ **Proper timing** - 1.5s minimum ensures splash is visible  
✅ **Fallback logo** - Shows club logo if splash image unavailable  
✅ **Smooth transitions** - Scaffold ensures proper widget hierarchy

## Visual Flow

**BEFORE ❌**
```
Native Splash (100ms) → ⚫ BLACK SCREEN (300ms) → Home Page
```

**AFTER ✅**
```
Native Splash (100ms) → 🖼️ Flutter Splash (1400ms) → Home Page
```

## Configuration

The splash screen uses assets configured in the theme:

| Priority | Asset Path | Purpose |
|----------|-----------|---------|
| 1 | `AppColors.loadingBgPath` | Full-screen splash image |
| 2 | `AppColors.splashLogoPath` | Alternative splash image |
| 3 | `AppColors.defaultLoadingBgPath` | Default fallback |
| 4 | `AppColors.logoPath` + `AppColors.background` | Logo on solid color |

## Testing

To verify the fix:

1. **Close the app completely**
2. **Launch the app**
3. **Expected behavior**:
   - Splash screen appears immediately
   - No black screen flash
   - Splash shows for ~1.5 seconds
   - Smooth transition to onboarding or home

## Native Splash Configuration

The native splash (shown during Flutter engine initialization) is configured in:

- `pubspec.yaml` - Lines 149-166
- `native_splash.yaml` - Full configuration
- Assets:
  - `assets/images/logos/splash_fullscreen.jpg` - Full-screen background
  - `assets/images/logos/venue_metro_logo.png` - Centered logo

## Related Files

- `wtlc/lib/push/rxp2app.dart` - Splash widget (lines 740-808)
- `wtlc/lib/main.dart` - FlutterNativeSplash initialization (line 45)
- `wtlc/pubspec.yaml` - Native splash configuration
- `wtlc/native_splash.yaml` - Native splash YAML config
