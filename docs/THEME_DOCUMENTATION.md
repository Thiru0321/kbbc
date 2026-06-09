# 🎨 Theme System Documentation

This document provides a visual overview of all elements controlled by the app's dynamic theming system.

---

## 📋 Table of Contents

1. [Theme Architecture](#theme-architecture)
2. [Color Palette](#color-palette)
3. [Typography](#typography)
4. [UI Components](#ui-components)
5. [Assets & Images](#assets--images)
6. [Layout Configuration](#layout-configuration)
7. [Sample Theme JSON](#sample-theme-json)

---

## 🏗️ Theme Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                       ThemeService                               │
│  ┌───────────────┐   ┌───────────────┐   ┌───────────────────┐ │
│  │ Remote JSON   │ → │ ThemeConfig   │ → │ AppColors         │ │
│  │ (server)      │   │ (data model)  │   │ AppTypography     │ │
│  └───────────────┘   └───────────────┘   └───────────────────┘ │
│         ↓                    ↓                     ↓            │
│  ┌───────────────┐   ┌───────────────┐   ┌───────────────────┐ │
│  │ SharedPrefs   │   │ Default       │   │ All UI Widgets    │ │
│  │ (cache)       │   │ Themes        │   │ use these colors  │ │
│  └───────────────┘   └───────────────┘   └───────────────────┘ │
└─────────────────────────────────────────────────────────────────┘
```

### Files Structure
```
lib/new_ui/theme/
├── theme_service.dart    # Loads & manages themes
├── theme_config.dart     # Data model for theme
├── app_colors.dart       # Color getters used throughout app
└── app_typography.dart   # Text styles using theme colors
```

---

## 🎨 Color Palette

### Primary Brand Colors
```
┌─────────────────────────────────────────────────────────────────┐
│ PRIMARY COLORS                                                   │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐                       │
│  │ Primary  │  │ Primary  │  │ Primary  │                       │
│  │ Light    │  │          │  │ Dark     │                       │
│  │ #E8C97A  │  │ #D4A853  │  │ #B8923D  │                       │
│  │          │  │  (Gold)  │  │          │                       │
│  └──────────┘  └──────────┘  └──────────┘                       │
│                                                                  │
│  Used for: Buttons, Icons, Highlights, Borders, Active states   │
└─────────────────────────────────────────────────────────────────┘
```

### Background Colors
```
┌─────────────────────────────────────────────────────────────────┐
│ BACKGROUND COLORS                                                │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌───────────────────┐  ┌───────────────────┐                   │
│  │    Background     │  │     Surface       │                   │
│  │     #F5F0E8       │  │     #FFFFFF       │                   │
│  │     (Cream)       │  │     (White)       │                   │
│  └───────────────────┘  └───────────────────┘                   │
│                                                                  │
│  ┌───────────────────┐                                          │
│  │  Surface Variant  │  ← Shimmer base color                   │
│  │     #FAF7F2       │                                          │
│  └───────────────────┘                                          │
│                                                                  │
│  Used for: Page backgrounds, Cards, Popups, Shimmer effects     │
└─────────────────────────────────────────────────────────────────┘
```

### Navigation Colors
```
┌─────────────────────────────────────────────────────────────────┐
│ NAVIGATION BAR                                                   │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ NavBar Background: #1A1A1A (Black)                       │    │
│  │                                                          │    │
│  │   [🏠]      [📋]      [🎁]      [👤]      [⋯]          │    │
│  │   Home      Offers    QR Code   Profile   More          │    │
│  │                                                          │    │
│  │  Icon: #FFFFFF (White)                                   │    │
│  │  Active: #D4A853 (Gold)                                  │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Text Colors
```
┌─────────────────────────────────────────────────────────────────┐
│ TEXT COLORS                                                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  textPrimary    #1A1A1A  ████████  Headlines, Titles            │
│  textSecondary  #666666  ████████  Subtitles, Descriptions      │
│  textTertiary   #999999  ████████  Captions, Hints              │
│  textOnPrimary  #FFFFFF  ████████  Text on gold buttons         │
│  textOnDark     #FFFFFF  ████████  Text on dark backgrounds     │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Semantic Colors
```
┌─────────────────────────────────────────────────────────────────┐
│ SEMANTIC COLORS                                                  │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  success  #4CAF50  🟢  Success messages, Available badges       │
│  warning  #FF9800  🟠  Warnings, Expiring soon badges           │
│  error    #E53935  🔴  Errors, New badges, Validation           │
│  info     #2196F3  🔵  Information, Links                       │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Card & Divider Colors
```
┌─────────────────────────────────────────────────────────────────┐
│ CARD COLORS                                                      │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ cardBackground: #FFFFFF                                  │    │
│  │ ─────────────────────────────────────────────────────── │    │
│  │                                                          │    │
│  │   Card Content                                          │    │
│  │                                                          │    │
│  │ cardBorder: #E0E0E0                                      │    │
│  │ cardShadow: #1A000000                                    │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  divider: #E0E0E0  ────────────────────────────────────         │
│  dividerLight: #F0F0F0  ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─          │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Badge Colors
```
┌─────────────────────────────────────────────────────────────────┐
│ BADGES                                                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐                 │
│  │    NEW     │  │  EXPIRING  │  │  AVAILABLE │                 │
│  │  #E53935   │  │  #FF9800   │  │  #4CAF50   │                 │
│  │   (Red)    │  │  (Orange)  │  │  (Green)   │                 │
│  └────────────┘  └────────────┘  └────────────┘                 │
│                                                                  │
│  Used on: Reward cards, Offer cards, What's On cards            │
└─────────────────────────────────────────────────────────────────┘
```

### Gradients
```
┌─────────────────────────────────────────────────────────────────┐
│ GRADIENTS                                                        │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  Primary Gradient (Cards, Buttons):                             │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ #F4BB58 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━► #FFF4E1  │    │
│  │ (Golden Yellow)                        (Light Cream)    │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  Secondary Gradient:                                            │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ #E8C97A ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━► #D4A853  │    │
│  │ (Light Gold)                            (Darker Gold)   │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  Service Card Gradient:                                         │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ #E8D9A0 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━► #D4C078  │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  Dark Gradient (NavBar):                                        │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ #2D2D2D ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━► #1A1A1A  │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📝 Typography

### Font Family
```
┌─────────────────────────────────────────────────────────────────┐
│ FONT: Raleway (Bundled in app for offline use)                  │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  assets/fonts/                                                  │
│  ├── Raleway-Regular.ttf                                        │
│  ├── Raleway-Medium.ttf                                         │
│  ├── Raleway-SemiBold.ttf                                       │
│  ├── Raleway-Bold.ttf                                           │
│  ├── Raleway-ExtraBold.ttf                                      │
│  ├── Raleway-Italic.ttf                                         │
│  └── Raleway-BoldItalic.ttf                                     │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Text Styles Hierarchy
```
┌─────────────────────────────────────────────────────────────────┐
│ TYPOGRAPHY SCALE                                                 │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  DISPLAY                                                        │
│  ═══════                                                        │
│  displayLarge    32px  Bold      Large headers                  │
│  displayMedium   28px  Bold      Page titles                    │
│  displaySmall    24px  SemiBold  Section headers                │
│                                                                  │
│  HEADLINE                                                       │
│  ════════                                                       │
│  headlineLarge   22px  Bold      Major sections                 │
│  headlineMedium  18px  SemiBold  Subsections                    │
│  headlineSmall   16px  SemiBold  Card headers                   │
│                                                                  │
│  TITLE                                                          │
│  ═════                                                          │
│  titleLarge      18px  SemiBold  Card titles                    │
│  titleMedium     16px  Medium    List item titles               │
│  titleSmall      14px  Medium    Smaller titles                 │
│                                                                  │
│  BODY                                                           │
│  ════                                                           │
│  bodyLarge       16px  Regular   Main content                   │
│  bodyMedium      14px  Regular   Descriptions                   │
│  bodySmall       12px  Regular   Secondary info                 │
│                                                                  │
│  LABEL                                                          │
│  ═════                                                          │
│  labelLarge      14px  SemiBold  Button text                    │
│  labelMedium     12px  Medium    Chips, tags                    │
│  labelSmall      10px  Medium    Small labels                   │
│                                                                  │
│  SPECIAL                                                        │
│  ═══════                                                        │
│  caption         12px  Regular   Captions                       │
│  overline        10px  Medium    Overline text                  │
│  button          14px  SemiBold  Button labels                  │
│  navLabel        10px  Medium    Nav bar labels                 │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🧩 UI Components Affected

### Headers
```
┌─────────────────────────────────────────────────────────────────┐
│ HOME HEADER (with background image)                             │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  headerBgPath: topheader.png                            │    │
│  │                                                          │    │
│  │  ┌────────┐         CLUB NAME                           │    │
│  │  │ LOGO   │         logoTextPath                        │    │
│  │  │        │                                              │    │
│  │  └────────┘         [🔔]                                │    │
│  │  logoPath            notification icon                   │    │
│  └─────────────────────────────────────────────────────────┘    │
│       ╰──────── rounded bottom corners ────────╯                │
│                                                                  │
├─────────────────────────────────────────────────────────────────┤
│ INNER PAGE HEADER (solid background)                            │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  background: AppColors.background                        │    │
│  │                                                          │    │
│  │     PAGE TITLE                                          │    │
│  │     (AppTypography.headlineMedium)                      │    │
│  │                                                          │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Cards
```
┌─────────────────────────────────────────────────────────────────┐
│ REWARD CARD / OFFER CARD / WHAT'S ON CARD                       │
├─────────────────────────────────────────────────────────────────┤
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  cardBackground                                          │    │
│  │  ┌─────────────────────────────────────────────────────┐ │    │
│  │  │                                                      │ │    │
│  │  │   [BADGE]  ← badgeNew/badgeExpiring/badgeAvailable  │ │    │
│  │  │                                                      │ │    │
│  │  │   Image (with logo fallback)                        │ │    │
│  │  │                                                      │ │    │
│  │  └─────────────────────────────────────────────────────┘ │    │
│  │                                                          │    │
│  │  TITLE         ← textPrimary                            │    │
│  │  Subtitle      ← textSecondary                          │    │
│  │  Expiry: 5 days ← textTertiary + warning/success        │    │
│  │                                                          │    │
│  │  cardBorder ─────────────────────────────────────────── │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Popups
```
┌─────────────────────────────────────────────────────────────────┐
│ THEMED POPUP STRUCTURE                                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│                              [✕] ← textPrimary                  │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │ ╭───────────────────────────────────────────────────╮   │    │
│  │ │ HEADER          ← primary (gold background)       │   │    │
│  │ │ Title           ← textOnPrimary (white text)      │   │    │
│  │ ╰───────────────────────────────────────────────────╯   │    │
│  │                                                          │    │
│  │   background: AppColors.background                       │    │
│  │                                                          │    │
│  │   Content text    ← textPrimary                         │    │
│  │   Secondary text  ← textSecondary                       │    │
│  │                                                          │    │
│  │   ┌─────────────────────────────────────────────────┐   │    │
│  │   │  INPUT FIELD   ← primary border (gold)          │   │    │
│  │   └─────────────────────────────────────────────────┘   │    │
│  │                                                          │    │
│  │         ╭───────────────────────╮                       │    │
│  │         │  SUBMIT BUTTON        │ ← primary bg, white   │    │
│  │         ╰───────────────────────╯      text             │    │
│  │                                                          │    │
│  │   border: primary (gold)                                │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Accordion/Expandable Sections
```
┌─────────────────────────────────────────────────────────────────┐
│ WALLET BALANCE / TIER ACCORDION                                 │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  COLLAPSED STATE:                                               │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  bg: white, border: primary (gold)                       │    │
│  │                                                          │    │
│  │  [💰] My Wallet Balance              [▼]                │    │
│  │   primary icon   textPrimary                             │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  EXPANDED STATE:                                                │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  bg: white, border: primary (gold)                       │    │
│  │                                                          │    │
│  │  [💰] My Wallet Balance              [▲]                │    │
│  │  ─────────────────────────────────────────────────────  │    │
│  │                                                          │    │
│  │  ┌───────────────────────────────────────────────────┐  │    │
│  │  │ Points Card   ← primary border, surfaceVariant bg │  │    │
│  │  │               ← primary icon                      │  │    │
│  │  └───────────────────────────────────────────────────┘  │    │
│  │                                                          │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Shimmer Loading
```
┌─────────────────────────────────────────────────────────────────┐
│ SHIMMER PLACEHOLDERS (Light Theme)                              │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  baseColor: surfaceVariant (#FAF7F2)                            │
│  highlightColor: surface (#FFFFFF)                              │
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  cardBackground                                          │    │
│  │  ┌─────────────────────────────────────────────────────┐ │    │
│  │  │  ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒  │ │    │
│  │  │  ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒  │ │    │
│  │  │  ▒▒▒▒▒▒▒▒▒▒▒ surfaceVariant ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒  │ │    │
│  │  │  ▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒  │ │    │
│  │  └─────────────────────────────────────────────────────┘ │    │
│  │                                                          │    │
│  │  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓    │    │
│  │  ▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓                        │    │
│  │                                                          │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### WebView Background
```
┌─────────────────────────────────────────────────────────────────┐
│ WEBVIEW LOADING STATE                                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │                                                          │    │
│  │  background: AppColors.background                        │    │
│  │                                                          │    │
│  │              ┌─────────────────┐                        │    │
│  │              │                 │                        │    │
│  │              │   THEME LOGO    │  ← 10% opacity         │    │
│  │              │   (watermark)   │    (watermark effect)  │    │
│  │              │                 │                        │    │
│  │              └─────────────────┘                        │    │
│  │                                                          │    │
│  │  [✕]  ← textPrimary (dark for light theme)             │    │
│  │  [📤] ← textPrimary                                     │    │
│  │                                                          │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 🖼️ Assets & Images

### Logo & Branding Assets
```
┌─────────────────────────────────────────────────────────────────┐
│ CONFIGURABLE ASSETS                                             │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  logoPath          Main club logo (used as image fallback)      │
│  logoTextPath      Logo text image (e.g., "LEISURE GROUP")      │
│  headerBgPath      Header background PNG                        │
│  navBarBgPath      Optional navbar background                   │
│  qrButtonPath      Custom QR button image                       │
│                                                                  │
├─────────────────────────────────────────────────────────────────┤
│ SPLASH & LOADING ASSETS                                         │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  splashLogoPath    Logo shown on splash screen                  │
│  splashBgPath      Full splash background image                 │
│  loadingBgPath     Loading/WebView background                   │
│                                                                  │
├─────────────────────────────────────────────────────────────────┤
│ FALLBACK DEFAULTS                                               │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  defaultLogoPath       assets/images/logos/venue_metro_logo.png       │
│  defaultLoadingBgPath  assets/images/logos/splash_fullscreen.jpg      │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Image Fallback Strategy (Logo-First)
```
┌─────────────────────────────────────────────────────────────────┐
│ BANNER / CARD IMAGE LOADING                                     │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  1. Show theme logo immediately (background layer)              │
│                                                                  │
│     ┌─────────────────────────────────────────────────────┐     │
│     │                                                      │     │
│     │              [ THEME LOGO ]                         │     │
│     │                                                      │     │
│     └─────────────────────────────────────────────────────┘     │
│                                                                  │
│  2. Network image loads on top                                  │
│                                                                  │
│     ┌─────────────────────────────────────────────────────┐     │
│     │ ╔═══════════════════════════════════════════════╗   │     │
│     │ ║   NETWORK IMAGE (loads over logo)             ║   │     │
│     │ ╚═══════════════════════════════════════════════╝   │     │
│     └─────────────────────────────────────────────────────┘     │
│                                                                  │
│  3. If network fails → logo remains visible                     │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📐 Layout Configuration

### NavBar Dimensions
```
┌─────────────────────────────────────────────────────────────────┐
│ NAVIGATION BAR LAYOUT                                           │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  qrButtonSize: 71.5              (QR button diameter)           │
│  qrButtonTopOffset: 45.0         (How far QR sits above bar)    │
│  navBarIconRowHeight: 60.0       (Height of icon row)           │
│  navBarVisiblePadding: 10.0      (Extra padding above icons)    │
│  navBarPngAspectRatio: 2.33      (PNG width/height ratio)       │
│  navBarPngVerticalShift: 38.0    (PNG vertical position)        │
│                                                                  │
│                    ┌───────┐                                    │
│                    │  QR   │ ← qrButtonSize                     │
│                    │Button │                                    │
│                    └───┬───┘                                    │
│                        │ qrButtonTopOffset                      │
│  ──────────────────────┼──────────────────────                  │
│  │ 🏠 │ 📋 │     │ 👤 │ ⋯ │ ← navBarIconRowHeight             │
│  ──────────────────────┴──────────────────────                  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

### Home Page Section Layouts
```
┌─────────────────────────────────────────────────────────────────┐
│ SECTION LAYOUT OPTIONS                                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  rewardsLayout: 'horizontal' | 'vertical'                       │
│  gamesLayout: 'horizontal' | 'vertical'                         │
│                                                                  │
│  HORIZONTAL (default):                                          │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  MY REWARDS                                              │    │
│  │  ┌────────┐  ┌────────┐  ┌────────┐                     │    │
│  │  │ Card 1 │  │ Card 2 │  │ Card 3 │  →→→               │    │
│  │  └────────┘  └────────┘  └────────┘                     │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
│  VERTICAL:                                                      │
│  ┌─────────────────────────────────────────────────────────┐    │
│  │  MY REWARDS                                              │    │
│  │  ┌─────────────────────────────────────────────────────┐ │    │
│  │  │ Full-width Card 1                                    │ │    │
│  │  └─────────────────────────────────────────────────────┘ │    │
│  │  ┌─────────────────────────────────────────────────────┐ │    │
│  │  │ Full-width Card 2                                    │ │    │
│  │  └─────────────────────────────────────────────────────┘ │    │
│  └─────────────────────────────────────────────────────────┘    │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📄 Sample Theme JSON

This JSON can be loaded from a remote server to customize the entire app:

```json
{
  "systemId": "venuemetro",
  "systemName": "Venue Metro",
  "fontFamily": "Raleway",
  
  "primary": "#D4A853",
  "primaryLight": "#E8C97A",
  "primaryDark": "#B8923D",
  
  "background": "#F5F0E8",
  "surface": "#FFFFFF",
  "surfaceVariant": "#FAF7F2",
  
  "navBar": "#1A1A1A",
  "navBarIcon": "#FFFFFF",
  "navBarIconActive": "#D4A853",
  
  "textPrimary": "#1A1A1A",
  "textSecondary": "#666666",
  "textTertiary": "#999999",
  "textOnPrimary": "#FFFFFF",
  "textOnDark": "#FFFFFF",
  
  "success": "#4CAF50",
  "warning": "#FF9800",
  "error": "#E53935",
  "info": "#2196F3",
  
  "cardBackground": "#FFFFFF",
  "cardBorder": "#E0E0E0",
  "cardShadow": "#1A000000",
  
  "accent": "#D4A853",
  "highlight": "#FFF8E7",
  
  "divider": "#E0E0E0",
  "dividerLight": "#F0F0F0",
  
  "badgeNew": "#E53935",
  "badgeExpiring": "#FF9800",
  "badgeAvailable": "#4CAF50",
  
  "primaryGradientStart": "#F4BB58",
  "primaryGradientEnd": "#FFF4E1",
  "secondaryGradientStart": "#E8C97A",
  "secondaryGradientEnd": "#D4A853",
  "serviceCardGradientStart": "#E8D9A0",
  "serviceCardGradientEnd": "#D4C078",
  
  "logoPath": "assets/images/logos/venue_metro_logo.png",
  "logoTextPath": "assets/images/logos/venuemetro_logotext.png",
  "headerBgPath": "assets/images/backgrounds/topheader.png",
  "splashLogoPath": "assets/images/logos/venue_metro_logo.png",
  "splashBgPath": "assets/images/logos/splash_fullscreen.jpg",
  "loadingBgPath": "assets/images/logos/splash_fullscreen.jpg",
  
  "qrButtonSize": 71.5,
  "qrButtonTopOffset": 45.0,
  "navBarIconRowHeight": 60.0,
  "navBarVisiblePadding": 10.0,
  
  "rewardsLayout": "horizontal",
  "gamesLayout": "horizontal"
}
```

---

## 🔄 Theme Loading Flow

```
┌─────────────────────────────────────────────────────────────────┐
│ APP STARTUP                                                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  1. ThemeService.initialize()                                   │
│     ├── Try load from SharedPreferences (cache)                 │
│     ├── If found → Use cached theme                             │
│     └── If not → Use default theme based on systemId            │
│                                                                  │
│  2. Background: Fetch fresh theme from server                   │
│     ├── GET {storage}/config/theme.json                         │
│     ├── Parse JSON → ThemeConfig                                │
│     ├── Update _currentTheme                                    │
│     └── Save to SharedPreferences (cache)                       │
│                                                                  │
│  3. App renders using ThemeService.current                      │
│     ├── AppColors.* → Dynamic colors                            │
│     ├── AppTypography.* → Dynamic text styles                   │
│     └── ThemeService.current.* → Assets, layout config          │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## ✅ Components Using Theme

| Component | Theme Properties Used |
|-----------|----------------------|
| **App Header** | background, logoPath, logoTextPath, headerBgPath, textPrimary |
| **Navigation Bar** | navBar, navBarIcon, navBarIconActive, navBarBgPath, qrButtonPath |
| **Cards** | cardBackground, cardBorder, cardShadow, primaryGradient |
| **Badges** | badgeNew, badgeExpiring, badgeAvailable |
| **Buttons** | primary, textOnPrimary |
| **Input Fields** | primary (border), textPrimary, background |
| **Popups** | background, primary, textPrimary, textOnPrimary |
| **Text** | textPrimary, textSecondary, textTertiary, fontFamily |
| **Shimmer** | surfaceVariant, surface, cardBackground |
| **WebViews** | background, logoPath (watermark), textPrimary (icons) |
| **Splash Screen** | splashBgPath, splashLogoPath |
| **Loading Screen** | loadingBgPath, primary (progress dots) |
| **Accordions** | primary (border, icons), background, textPrimary |

---

*Last updated: January 2026*
