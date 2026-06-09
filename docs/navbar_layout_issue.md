# Nav Bar Layout Issue

## Current Problem
The bottom navigation bar PNG with the notch curve is not displaying correctly. Only the black background fills the area while the PNG with the curved notch is not visible or positioned incorrectly.

## What We Want
1. **PNG at full width**: The nav bar PNG (`nav_bar_bg.png`) should stretch to 100% screen width
2. **PNG at the bottom**: The PNG should be positioned at the absolute bottom of the screen
3. **QR button above notch**: The QR button should hover above the notch curve in the PNG
4. **Icons in the bar area**: The navigation icons (Home, What's On, MyWallet, Profile) should be positioned in the visible bar area of the PNG
5. **Safe area handled**: The area below the nav bar (home indicator area on iPhone) should be black to match the nav bar

## PNG Details
- File: `assets/images/backgrounds/shapes/nav_bar_bg.png`
- Original dimensions: 860 x 369 pixels
- Aspect ratio: ~2.33:1
- Features: Rounded top corners, center notch/curve for QR button

## Layout Structure (from bottom to top)
```
┌─────────────────────────────────────────┐
│           Content Area                  │
├─────────────────────────────────────────┤
│        [QR Button - hovering]           │  ← QR button overlaps into content area
├────────────┬─────────┬──────────────────┤
│   Home     │ notch   │    Profile       │  ← PNG top edge with notch
│   What's On│  curve  │    MyWallet      │  ← Icons in visible bar area
├────────────┴─────────┴──────────────────┤
│         Safe Area (black fill)          │  ← Home indicator area
└─────────────────────────────────────────┘
```

## Current Issues
1. The PNG is not visible - only black background shows
2. The safe area handling is interfering with PNG positioning
3. Multiple `SafeArea` wrappers in the widget tree complicate positioning
4. The `bottom` positioning calculations aren't accounting for all factors

## Files Involved
- `lib/screens/Navbar.dart` - Custom nav bar widget
- `lib/custom-widget-tabs.widget.dart` - Main tab view with SafeArea wrapper
- `lib/persistentBottomNavigationBar/` - Navigation bar framework

## Debug Approach
1. Remove all black fill layers
2. Position PNG only at bottom: 0
3. Verify PNG displays correctly
4. Then add icons and QR button positioning
5. Finally add black fill for safe area

---

## Troubleshooting Log (Jan 10, 2026)

### Problem Summary
The PNG navbar is **not rendering edge-to-edge** - there are visible gaps/margins on the left and right sides between the PNG and the screen edges.

### What We Tried

#### 1. SafeArea Modifications
- **File**: `lib/custom-widget-tabs.widget.dart`
- Added `left: false, right: false, bottom: false` to SafeArea
- **Result**: No change - gaps still present

#### 2. SafeArea in PersistentBottomNavBar
- **File**: `lib/persistentBottomNavigationBar/models/persistent_bottom_nav_bar.widget.dart`
- Added `left: false, right: false` to SafeArea wrappers in `_navBarWidget()`
- **Result**: No change

#### 3. Replaced Center with SizedBox.expand
- **File**: `lib/custom-widget-tabs.widget.dart`
- Changed `Center` wrapper to `SizedBox.expand`
- **Result**: No change

#### 4. Removed SafeArea/SizedBox wrapper for custom widgets
- **File**: `lib/persistentBottomNavigationBar/models/persistent_bottom_nav_bar.widget.dart`
- When `margin.bottom == 0`, pass `customNavBarWidget` directly without SafeArea/SizedBox wrapper
- **Result**: Container background became edge-to-edge, but PNG inside still had gaps

#### 5. MediaQuery.removePadding
- **File**: `lib/persistentBottomNavigationBar/models/persistent_nav_bar_scaffold.widget.dart`
- Wrapped navbar with `MediaQuery.removePadding(removeLeft: true, removeRight: true, removeBottom: true)`
- **Result**: Container edge-to-edge, PNG still had gaps

#### 6. Various Image.asset approaches in Navbar.dart
- `fit: BoxFit.fill` with `width: double.infinity`
- `fit: BoxFit.fill` with `width: screenWidth`
- LayoutBuilder to get actual constraints
- OverflowBox to force screenWidth
- Container with DecorationImage
- **Result**: All showed same gap issue

#### 7. Negative Positioning (Current Approach)
- **File**: `lib/screens/Navbar.dart`
- Using `left: -20, right: -20` to extend PNG beyond container bounds
- **Result**: Helps cover the gaps by extending the image

### Key Finding
Using a colored background (cyan/red/green) revealed:
- The **Container/background IS edge-to-edge** (no gaps)
- The **PNG Image inside has gaps** - not filling the full container width

This suggests the constraint limiting the PNG width is somewhere in how Flutter's Image widget handles layout, or there's implicit padding we haven't identified.

### Files Modified
1. `lib/screens/Navbar.dart` - Main navbar widget
2. `lib/custom-widget-tabs.widget.dart` - Tab view wrapper
3. `lib/persistentBottomNavigationBar/models/persistent_bottom_nav_bar.widget.dart` - Nav bar wrapper
4. `lib/persistentBottomNavigationBar/models/persistent_nav_bar_scaffold.widget.dart` - Scaffold wrapper

### Current Workaround
Using negative `left`/`right` values in Positioned widget to extend PNG beyond visible bounds:
```dart
Positioned(
  bottom: bottomInset,
  left: -20,  // Extend beyond left edge
  right: -20, // Extend beyond right edge
  height: pngHeight,
  child: Image.asset(
    'assets/images/backgrounds/shapes/nav_bar_bg.png',
    fit: BoxFit.fill,
  ),
),
```

### Still Investigating
- Why does the Image widget not fill its Positioned container?
- Is there hidden padding in the PersistentTabView widget tree?
- Could the PNG asset itself have transparent padding?
