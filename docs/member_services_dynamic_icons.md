# Member Services Dynamic Icons Implementation

**Date:** 2026-01-23  
**Component:** Member Services Panel (Home Page)  
**File:** `wtlc/lib/app/presentation/home/view/home_page.dart`

## Summary

Updated member services to use **dynamic icons from the backend** instead of hardcoded emojis, while maintaining emoji fallbacks for better resilience.

## Problem

Member services were displaying hardcoded emojis (🍽️, 📅, 🏨, 🪑, 🚕) even though the backend was providing dynamic image URLs in the `IMG` field. These images were being fetched but ignored.

## Solution

Modified all 5 member service types to prioritize backend images with emoji fallbacks:

### Before ❌
```dart
memberServices.add(MemberServiceItem(
  title: t,
  subtitle: 'Order Food & Drinks',
  actionText: 'Order Now →',
  emoji: '🍽️', // Always shows emoji
  onTap: () => _handleFnbOrderingTap(url, t),
));
```

### After ✅
```dart
memberServices.add(MemberServiceItem(
  title: t,
  subtitle: 'Order Food & Drinks',
  actionText: 'Order Now →',
  imageUrl: img.isNotEmpty ? img : null, // Try backend image first
  emoji: img.isEmpty ? '🍽️' : null, // Fallback emoji if no image
  onTap: () => _handleFnbOrderingTap(url, t),
));
```

## Display Priority (Handled by `member_services_panel.dart`)

The `_ServiceCard` widget already implements the correct priority:

1. **Emoji** (if provided) - Now only used as fallback
2. **Network Image URL** (`imageUrl`) - Now receives backend `IMG` field ✅
3. **Local Icon Path** (`iconPath`) - For static assets
4. **Fallback Logo** - Last resort

## Updated Services

All 5 member service types now use dynamic icons:

| Service | Backend Field | Fallback Emoji |
|---------|---------------|----------------|
| FnB Ordering | `fnbOrdering['IMG']` | 🍽️ |
| Event Booking | `eventBooking['IMG']` | 📅 |
| Resort Booking | `resortBooking['IMG']` | 🏨 |
| Table Booking | `tableBooking['IMG']` | 🪑 |
| Transport Booking | `transportBooking['IMG']` | 🚕 |

## Backend Data Structure

Each service provides:
- `T`: Title text
- `IMG`: Image URL (now used!)
- `PIMG`: Alternate image (currently unused)
- `URL`: Action URL

## Benefits

✅ **Dynamic branding** - Clubs can customize service icons from backend  
✅ **Consistency** - Icons match the club's visual identity  
✅ **Fallback graceful** - Emoji appears if image unavailable  
✅ **No breaking changes** - Existing functionality preserved

## Testing

To test:
1. Ensure backend provides `IMG` URLs for member services
2. Images should display instead of emojis
3. If `IMG` is empty/null, emoji fallback should appear
4. Network errors should show fallback logo

## Related Files

- `wtlc/lib/app/presentation/home/view/home_page.dart` - Member services data loading
- `wtlc/lib/new_ui/widgets/cards/member_services_panel.dart` - Display logic
