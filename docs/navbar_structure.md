# Navbar Structure & Layering Documentation

## Overview

The navbar uses a custom-drawn shape (via CustomPainter) with a transparent "notch" cutout in the center for the QR button. The key challenge is ensuring proper z-order so that:
- The navbar shape is on top
- Page content is visible through the transparent notch
- The background color only shows where content doesn't cover

## Final Z-Order (Top to Bottom)

```
┌─────────────────────────────────────────────────────┐
│  TOP: Navbar (Custom shape with notch + icons)     │
├─────────────────────────────────────────────────────┤
│  MIDDLE: Page Content (scrollable, extends behind   │
│          navbar so it shows through the notch)      │
├─────────────────────────────────────────────────────┤
│  BOTTOM: Background Color (red for debug, theme     │
│          color for production - only visible where  │
│          content doesn't cover)                     │
└─────────────────────────────────────────────────────┘
```

## Key Files

### 1. `lib/persistentBottomNavigationBar/models/persistent_nav_bar_scaffold.widget.dart`

This is the main scaffold that controls the overall layout.

**Stack Structure (lines ~230-260):**
```dart
child: Stack(
  children: <Widget>[
    // 1. BOTTOM: Background layer (behind everything)
    Positioned.fill(
      child: Container(
        color: ThemeService.isInitialized 
            ? ThemeService.current.background 
            : const Color(0xFFF5F0E8), // Dynamic from theme
      ),
    ),
    // 2. MIDDLE: Content layer (scrollable page content)
    content,
    // 3. TOP: Navbar layer (PNG with transparent notch + icons)
    MediaQuery.removePadding(
      ...
      child: Align(
        alignment: Alignment.bottomCenter,
        child: widget.tabBar...,
      ),
    ),
  ],
),
```

**Critical Setting - Content Padding (line ~193):**
```dart
// Force contentPadding = 0 so content extends behind navbar and shows through notch
contentPadding = 0;
```

This is essential! Without this, the content has bottom padding that creates a gap, causing the background to show through the notch instead of the content.

**Screen Wrapper (line ~434):**
```dart
DecoratedBox _buildScreens() => DecoratedBox(
  decoration: const BoxDecoration(color: Color(0x00000000)), // MUST be transparent
  ...
);
```

### 2. `lib/persistentBottomNavigationBar/models/persistent_bottom_nav_bar_styles.widget.dart`

**colorBehindNavBar (line ~34):**
```dart
this.colorBehindNavBar = const Color(0x00000000), // Transparent
```

### 3. `lib/screens/Navbar.dart`

The custom navbar widget with the PNG background.

**Key Layout Constants (`_NavBarLayout` class):**
```dart
static double get pngHeight => 110.0;           // Shape height (from aspect ratio)
static double get qrCircleScale => 1.1;         // QR button scale (110%)
static double get qrButtonTopOffset => 45.0;    // QR button vertical position
static double get stripHeight => 17.5;          // Strip below shape
static Color get stripColor => ThemeService.isInitialized 
    ? ThemeService.current.navBar 
    : const Color(0xFF1A1A1A);                  // Dynamic from theme
```

**Stack Structure in Navbar:**
```dart
Stack(
  clipBehavior: Clip.none,
  children: [
    // 1. Safe Area fill (bottom device padding)
    if (bottomInset > 0)
      Positioned(bottom: 0, height: bottomInset, child: Container(color: stripColor)),
    
    // 2. Background strip (fills gap between navbar shape and safe area)
    Positioned(bottom: bottomInset, height: stripHeight, child: Container(color: stripColor)),
    
    // 3. Custom Shape Background (rounded rect with semicircular notch cutout)
    Positioned(bottom: bottomInset + stripHeight, child: CustomPaint(
      painter: _NavBarShapePainter(color: stripColor, notchRadius: ...),
    )),
    
    // 4. Navigation icons (positioned on the navbar shape)
    Positioned(..., child: Row(children: [icons...])),
    
    // 5. QR Button (centered circle with icon, extends above navbar)
    Positioned(child: GestureDetector(child: CircularQrButton)),
  ],
)
```

## Visual Diagram

```
                    ┌──────────────────────────────────────┐
                    │          Page Content                │
                    │     (scrolls behind navbar)          │
                    │                                      │
┌───────────────────┼──────────────────────────────────────┼───────────────────┐
│                   │                                      │                   │
│   ┌───────────────┴───────────┐  ┌───────────────────────┴───────────────┐   │
│   │                           │  │                                       │   │
│   │      [QR Button]          │  │     Content visible through notch     │   │
│   │                           │  │                                       │   │
├───┴───────────────────────────┴──┴───────────────────────────────────────┴───┤
│ ████████████████████████████████████████████████████████████████████████████ │
│ █  [Home]    [What's On]                    [MyWallet]    [Profile]       █ │
│ ████████████████████████████████████████████████████████████████████████████ │
│ █████████ CUSTOM SHAPE (black with transparent notch cutout) ██████████████ │
├──────────────────────────────────────────────────────────────────────────────┤
│                        Strip (17.5px, theme color)                           │
├──────────────────────────────────────────────────────────────────────────────┤
│                        Safe Area (device-specific)                           │
└──────────────────────────────────────────────────────────────────────────────┘
```

## Common Issues & Solutions

### Issue: Black/solid color shows through notch instead of content
**Cause:** Content has bottom padding, creating a gap where background shows through.
**Solution:** Set `contentPadding = 0` in `persistent_nav_bar_scaffold.widget.dart`

### Issue: Background shows on top of content
**Cause:** Wrong z-order in Stack - background layer above content layer.
**Solution:** Ensure Stack order is: Background → Content → Navbar

### Issue: Debug colors visible in production
**Cause:** Debug mode left enabled or hardcoded debug colors.
**Solution:** 
- In `Navbar.dart`: Set `debugOverlay = false`
- In scaffold: Change `Colors.red` to theme color or transparent

## Theming

Both the navbar strip and content background colors are dynamic from `ThemeService`:

```dart
// In Navbar.dart - strip color (black navbar area)
static Color get stripColor => ThemeService.isInitialized 
    ? ThemeService.current.navBar 
    : const Color(0xFF1A1A1A);

// In persistent_nav_bar_scaffold.widget.dart - background behind notch
color: ThemeService.isInitialized 
    ? ThemeService.current.background 
    : const Color(0xFFF5F0E8);
```

Theme configuration in `lib/new_ui/theme/theme_config.dart`:
```dart
final Color navBar;      // Default: #1A1A1A (dark gray/black) - navbar strip
final Color background;  // Default: #F5F0E8 (cream) - page/content background
```

To customize per client, update the theme JSON:
```json
{
  "navBar": "#1A1A1A",
  "background": "#F5F0E8"
}
```

## Debug Mode

To enable debug colors for visual debugging:

1. In `Navbar.dart`, set `debugOverlay = true` to see:
   - Pink: Strip area
   - Cyan: Main container bounds

2. In scaffold, change background color to `Colors.red` to verify z-order

## Assets

- ~~PNG navbar image: `assets/images/tab_bg.png`~~ **DEPRECATED** - Now using CustomPaint with `_NavBarShapePainter`
- ~~QR circle image: `assets/images/qr_circle.png`~~ **DEPRECATED** - Now using Circle Container with SVG icon

**Current Implementation (January 2026):**
- **Navbar Background**: Custom-drawn shape using `_NavBarShapePainter` (CustomPainter)
  - Rounded rectangle with semicircular notch cutout at top center
  - Dynamic color from `ThemeService.current.navBar`
  - Corner radius: 24px
  - Notch radius: QR button size / 2 + 8px padding

- **QR Button**: `_QrButton` widget with circular Container
  - Circle shape with `BoxShape.circle`
  - SVG icon from `AppAssets.wtlcNavProfileQr`
  - Shadow effect with 8px blur radius

## Recent Changes (January 22, 2026)

### Migration from PNG to Programmatic Shapes

1. **QR Button** (previously PNG, now Circle + Icon):
   - Old: `Image.asset('assets/images/backgrounds/shapes/qr_button.png')`
   - New: `Container` with `BoxShape.circle` + `SvgPicture.asset()`
   - Benefits: Dynamic theming, better scaling, smaller bundle size

2. **Navbar Background** (previously PNG, now CustomPaint):
   - Old: `Image.asset('assets/images/backgrounds/shapes/nav_bar_bg.png')`
   - New: `CustomPaint` with `_NavBarShapePainter`
   - Benefits: Perfect pixel alignment, dynamic theming, no asset loading, smaller bundle size
   - Shape: Rounded rectangle (24px corners) with semicircular notch at top center

### Code Location
- Implementation: `lib/screens/Navbar.dart`
  - Line ~186-203: CustomPaint for navbar background
  - Line ~376-413: `_QrButton` widget (Circle + Icon)
  - Line ~415-505: `_NavBarShapePainter` custom painter class

---

*Last updated: January 22, 2026*
*Related files: persistent_nav_bar_scaffold.widget.dart, Navbar.dart, theme_config.dart*
