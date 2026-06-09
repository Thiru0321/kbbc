# New UI Architecture

## Overview
This folder contains the new UI implementation for the club app. The design follows a component-based architecture with theming support for multiple clubs.

## Design Reference
- **Primary Reference:** TwinStars Club Design
- **Color Scheme:** Gold/Amber accent on Cream/Off-white background
- **Style:** Modern, clean, premium feel

---

## Folder Structure

```
new_ui/
├── theme/                 # Theme configuration
│   ├── app_theme.dart     # Main theme provider
│   ├── app_colors.dart    # Color palette definitions
│   └── app_typography.dart # Font styles
│
├── widgets/               # Reusable UI components
│   ├── navigation/
│   │   └── bottom_nav_bar.dart
│   ├── header/
│   │   └── app_header.dart
│   ├── carousel/
│   │   └── hero_banner_carousel.dart
│   ├── cards/
│   │   ├── member_services_card.dart
│   │   ├── promotion_card.dart
│   │   ├── reward_card.dart
│   │   ├── event_card.dart
│   │   └── stamp_card.dart
│   └── common/
│       └── footer_widget.dart
│
├── screens/               # Full page screens
│   ├── home_screen.dart
│   ├── whats_on_screen.dart
│   ├── wallet_screen.dart
│   └── profile_screen.dart
│
└── models/                # UI-specific data models (if needed)
    └── ...
```

---

## Component to API Mapping

| UI Component | Data Source | Item Type | API/Table |
|--------------|-------------|-----------|-----------|
| Hero Banner Carousel | Quick Views | `ITEM_QUICKVIEWS` (0x64) | `itemCompTable.getItemCompDataforItemType()` |
| My Rewards Section | My Offers | `ITEM_MYOFFERS` (0x58) | `ticketCompTable.getTicketCompData()` |
| Member Services | Device Config | - | `deviceConfigTable.getDeviceConfigData()` → SubSystems |
| Promotions | Promotions | `ITEM_PROMOTION` (0x22) | `itemCompTable` |
| Events | Events | `ITEM_EVENT` (0x33) | `itemCompTable` |
| Gift Shop | Gift Shop | `ITEM_GIFTSHOP` (0x79) | `itemCompTable` |
| What's On | What's Up | `ITEM_WHATSUP` (0x55) | `itemCompTable` |
| Stamp Cards | Stamp It | `ITEM_STAMPIT` (0x78) | `itemCompTable` |
| Interests | Interests | `ITEM_INTERESTS` (0x77) | `itemCompTable` |
| About Us | About | `ITEM_ABOUTUS` (0x44) | `itemCompTable` |

---

## Item Types Reference

```dart
const int ITEM_MYOFFERS = 0x58;      // My Rewards/Offers
const int ITEM_QUICKVIEWS = 0x64;    // Banner carousel items
const int ITEM_PROMOTION = 0x22;     // Promotions
const int ITEM_EVENT = 0x33;         // Events
const int ITEM_GIFTSHOP = 0x79;      // Gift shop items
const int ITEM_WHATSUP = 0x55;       // What's on
const int ITEM_STAMPIT = 0x78;       // Stamp/Loyalty cards
const int ITEM_INTERESTS = 0x77;     // User interests
const int ITEM_MASTER = 0x63;        // Master data
const int ITEM_ABOUTUS = 0x44;       // About us content
const int ITEM_FNB = 0x59;           // Food & Beverage
const int ITEM_INFO = 0x60;          // Info pages
```

---

## Screens Breakdown

### 1. Home Screen
Components:
- App Header (logo + category icons)
- Hero Banner Carousel (ITEM_QUICKVIEWS)
- Member Services Card (from SubSystems)
- Daily Promotions (ITEM_PROMOTION)
- For Me Section (personalized)
- My Rewards List (ITEM_MYOFFERS / ticketCompTable)
- Footer

### 2. What's On Screen
Components:
- App Header
- Events List (ITEM_EVENT)
- Promotions (ITEM_PROMOTION)
- What's Up content (ITEM_WHATSUP)

### 3. My Wallet Screen
Components:
- QR Code Display
- Points Balance
- Wallet Cards (patronWalletType)
- Transaction History

### 4. Profile Screen
Components:
- Profile Header (avatar, name, member ID)
- Points Summary
- Membership Tier
- Settings List
- Preferences

---

## Theme Variables

### Colors (TwinStars Example)
```dart
primaryColor: #D4A853 (Gold/Amber)
backgroundColor: #F5F0E8 (Cream)
surfaceColor: #FFFFFF (White)
navBarColor: #1A1A1A (Black)
textPrimary: #1A1A1A (Black)
textSecondary: #666666 (Gray)
accentColor: #D4A853 (Gold)
```

### Typography
- **Logo Font:** Custom/Brand specific
- **Headings:** Bold, prominent
- **Body:** Clean, readable
- **Captions:** Smaller, muted

---

## Build Order

1. ✅ Create folder structure
2. ⬜ Theme system (colors, typography)
3. ⬜ Bottom Navigation Bar
4. ⬜ App Header
5. ⬜ Hero Banner Carousel
6. ⬜ Member Services Card
7. ⬜ Reward Card variants
8. ⬜ Stamp Card
9. ⬜ Home Screen assembly
10. ⬜ Additional screens

---

## Usage

To use the new UI, the app will have a feature flag or configuration to switch between old and new UI:

```dart
// In main.dart or app configuration
final bool useNewUI = AppConfig.useNewUI;

if (useNewUI) {
  return NewUIApp();
} else {
  return CurrentApp();
}
```
