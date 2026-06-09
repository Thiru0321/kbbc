# Register/Member WebView Guide

## Overview

This document explains which webview files handle the registration and member details pages in the WTLC app.

## Files Overview

There are **three main register/member webview files**:

### 1. `commonregister.dart` ⭐ **PRIMARY MEMBER DETAILS PAGE**

**Location:** `/lib/registerpage/commonregister.dart`

**Used For:**
- **"MEMBER DETAILS"** page (shown when user taps to register/connect membership)
- The main registration form for existing members to link their membership

**Key Characteristics:**
- AppBar title: `"MEMBER DETAILS"` (from `Strings.memberReg`)
- Background: `AppColors.primary` (dark blue, no image/logo)
- Uses `InAppWebView` with `transparentBackground: true`
- Header color: `ThemeColors.primaryColor` (dark blue)
- Contains lifecycle management for preventing crashes

**How to Identify:**
```dart
// Line 443
title: Text(Strings.memberReg.toUpperCase())
// Displays: "MEMBER DETAILS"
```

**Configuration:**
```dart
Container(
  decoration: BoxDecoration(
    color: AppColors.primary  // Dark blue background, no logo
  ),
  child: Scaffold(
    backgroundColor: Colors.transparent,
    appBar: AppBar(
      title: Text("MEMBER DETAILS"),
      backgroundColor: ThemeColors.primaryColor,
    ),
    body: InAppWebView(
      transparentBackground: true,
      // ... webview content
    )
  )
)
```

---

### 2. `memberregister.dart` (Guest Details)

**Location:** `/lib/registerpage/memberregister.dart`

**Used For:**
- **"GUEST DETAILS"** page (for guest registration)
- Form for users who don't have a membership

**Key Characteristics:**
- AppBar title: `"Guest Details"` (uppercase)
- Background: `AppColors.background` (light cream color, no image/logo)
- Simpler implementation than commonregister
- Has commented-out `applyOpacityToContent()` function

**How to Identify:**
```dart
// Line 97
title: Text('Guest Details'.toUpperCase())
```

**Configuration:**
```dart
Container(
  decoration: BoxDecoration(
    color: AppColors.background  // Light cream, no logo
  ),
  child: Scaffold(...)
)
```

---

### 3. `browserviewwidget.dart` (Generic WebView)

**Location:** `/lib/registerpage/browserviewwidget.dart`

**Used For:**
- Generic webview for various HTML content (not specifically for member registration)
- External URLs, feedback forms, general HTML display
- Multiple use cases throughout the app

**Key Characteristics:**
- More versatile, handles multiple page types
- Can show different titles based on `widget.title` parameter
- Background: `AppColors.background` (for content area)
- Header: `AppColors.primary` (for status bar and header)
- Has `applyOpacityToContent()` function that makes body transparent

**How to Identify:**
- Dynamic title based on input
- Checks for `widget.title?.toUpperCase() == 'REGISTER'`
- More complex with multiple page type handlers

**Configuration:**
```dart
Container(
  color: AppColors.background,  // Content background
  child: Stack(
    children: [
      SafeArea(
        child: Scaffold(
          appBar: PreferredSize(
            child: Container(
              color: AppColors.primary,  // Header background
              // ...
            )
          ),
          body: InAppWebView(
            transparentBackground: true,
            // ...
          )
        )
      )
    ]
  )
)
```

---

## Quick Reference Table

| File | Page Title | Background Color | Used For |
|------|------------|------------------|----------|
| **commonregister.dart** | MEMBER DETAILS | `AppColors.primary` (dark blue) | Main member registration/linking |
| **memberregister.dart** | Guest Details | `AppColors.background` (cream) | Guest registration |
| **browserviewwidget.dart** | Dynamic/Various | `AppColors.background` | Generic HTML/URL content |

---

## How to Find Which WebView is Being Used

### Method 1: Check the Title
Look at the AppBar title in the app:
- **"MEMBER DETAILS"** → `commonregister.dart`
- **"Guest Details"** → `memberregister.dart`
- Other titles → likely `browserviewwidget.dart`

### Method 2: Search for String Usage
```bash
# Find where "MEMBER DETAILS" (Strings.memberReg) is used
grep -r "Strings.memberReg" lib/

# Find where title is set
grep -r "Member Details" lib/
```

### Method 3: Check Navigation Code
Look at where the page is being navigated to:
```dart
// commonregister.dart usage example
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => Commonregister(
      memberpath: htmlContent,
      guest: guestType,
      w: 'w',
    )
  )
);
```

---

## Common Modifications

### Changing Background Color

**For Member Details page (`commonregister.dart`):**
```dart
// Line ~430
Container(
  decoration: BoxDecoration(
    color: AppColors.primary  // Change this
  )
)
```

**For Guest Details page (`memberregister.dart`):**
```dart
// Line ~84
Container(
  decoration: BoxDecoration(
    color: AppColors.background  // Change this
  )
)
```

### Removing Background Logo/Image

Both `commonregister.dart` and `memberregister.dart` previously had:
```dart
decoration: BoxDecoration(
  color: AppColors.background,
  image: DecorationImage(
    image: AssetImage(AppColors.loadingBgPath ?? AppColors.defaultLoadingBgPath),
    fit: BoxFit.cover
  )
)
```

This has been **removed** to prevent logo from showing behind the form. Now only solid color is used.

### Adjusting Header Font (NunitoSans Variable Font)

The header title uses `CustomTextStyle.getAppBarTitleStyle()` which has been updated to use variable font styling:

```dart
// In custom_text_style.dart
static TextStyle getAppBarTitleStyle(Color color) => TextStyle(
  fontFamily: Constant.fontFamily,
  color: color,
  fontVariations: const [FontVariation('wght', 700)],  // Instead of fontWeight
  fontSize: 16,
);
```

---

## Related Files

- **`/lib/app/constant/strings.dart`** - Contains `memberReg = "Member Details"` string constant
- **`/lib/app/constant/custom_text_style.dart`** - Text styles for headers (updated for variable fonts)
- **`/lib/registerpage/verify.dart`** - Verification page after registration
- **`/lib/screens/loadingscreen.dart`** - Loading screen shown during webview load

---

## Troubleshooting

### Issue: Wrong webview file modified
**Solution:** Check the page title to identify which file to edit. "MEMBER DETAILS" = `commonregister.dart`

### Issue: Background changes not showing
**Solution:** Hot restart (not just hot reload) is required for BoxDecoration changes

### Issue: Logo still showing behind form
**Solution:** Ensure the `image: DecorationImage(...)` is completely removed from the BoxDecoration, not just commented out

### Issue: Multiple register pages exist, which one to use?
**Solution:** 
- User has existing membership → `commonregister.dart` (MEMBER DETAILS)
- User is guest/new → `memberregister.dart` (Guest Details)
- Generic HTML content → `browserviewwidget.dart`

---

## Version History

| Date | Change | File |
|------|--------|------|
| 2026-01 | Removed background logo image | commonregister.dart, memberregister.dart |
| 2026-01 | Changed to AppColors.primary background | commonregister.dart |
| 2026-01 | Updated header font to use fontVariations | custom_text_style.dart |
| 2026-01 | Documentation created | REGISTER_WEBVIEW_GUIDE.md |

---

## See Also

- [Silent Push Refresh](./SILENT_PUSH_REFRESH.md) - How content updates work
- [Webview Background Fix](./webview_changes.md) - Previous webview background fixes
- [Theme Documentation](./theme_documentation.md) - AppColors reference
