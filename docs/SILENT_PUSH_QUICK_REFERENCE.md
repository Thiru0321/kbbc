# Silent Push Quick Reference

## 🚀 Quick Start

### Send a Test Silent Push

```bash
curl -X POST https://fcm.googleapis.com/fcm/send \
  -H "Authorization: key=YOUR_SERVER_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "/topics/all",
    "priority": "high",
    "content_available": true,
    "data": {"update": "MYOFFERS_UPDATE"}
  }'
```

---

## 📋 Item Types Reference

| Update Code | Item Type | Pages Affected | Use When |
|-------------|-----------|----------------|----------|
| `MYOFFERS_UPDATE` | 1 | Home, My Rewards | Rewards/offers change |
| `FACILITIES_UPDATE` | 2 | Home | Banners change |
| `FACILITIES12_UPDATE` | 3 | Home | Member services change |
| `INTERESTS_UPDATE` | 4 | Home, Favourites | Favourites/categories change |
| `GAMES_UPDATE` | 5 | Home, Games | Games change |
| `GIFTSHOP_UPDATE` | 6 | Giftshop | Giftshop items change |
| `TICKETS_UPDATE` | 7 | What's On | Event tickets change |
| `REFRESH_ALL` | -1 | All Pages | Major update |

---

## 🔍 Debug Checklist

### Is it working?

Look for these logs in order:

```
1. ✅ Push received
2. 🔔 Processing message data
3. 🔄 Silent push detected: [UPDATE_CODE]
4. 📢 RefreshService: Broadcasting refresh event
5. 🔄 [Page Name]: Received refresh event
6. 🔄 [Page Name]: Handling refresh
7. ✅ [Page Name]: Refresh completed
```

### If something's wrong:

**Missing log #1?** → FCM configuration issue  
**Missing log #2?** → Check `rxp2app.dart`  
**Missing log #3?** → Check update code format  
**Missing log #4?** → Check `custom-widget-tabs.widget.dart`  
**Missing log #5?** → Check page listener setup  
**Missing log #6?** → Page not mounted or wrong item type  
**Missing log #7?** → Error in refresh handler  

---

## 📱 Supported Pages

| Page | File | Listens For |
|------|------|-------------|
| Home | `home_page.dart` | 1, 2, 3, 4, 5, -1 |
| My Rewards | `myrewards.dart` | 1, -1 |
| Games | `mygame.dart` | 5, -1 |
| Giftshop | `giftshop_page.dart` | 6, -1 |
| Favourites | `favourites_page.dart` | 4, -1 |
| Notifications | `notifications_page.dart` | -1 |
| Profile | `profile_screen.dart` | -1 |
| What's On | `item_page.dart` | Any, -1 |

---

## 💻 Code Snippets

### Add to New Page

```dart
// 1. Import
import 'package:wtlc/app/services/refresh_service.dart';
import 'dart:async';

// 2. Add variable
StreamSubscription<RefreshEvent>? _refreshSubscription;

// 3. Setup in initState
void _setupRefreshListener() {
  _refreshSubscription = RefreshService().refreshStream.listen((event) {
    if (!mounted) return;
    
    if (event.itemType == ITEM_MYOFFERS || event.itemType == -1) {
      _handleSilentPushRefresh();
    }
  });
}

// 4. Implement handler
Future<void> _handleSilentPushRefresh() async {
  // Reload your data here
}

// 5. Clean up
@override
void dispose() {
  _refreshSubscription?.cancel();
  super.dispose();
}
```

### Backend (Node.js)

```javascript
const admin = require('firebase-admin');

async function sendUpdate(updateType) {
  await admin.messaging().send({
    topic: 'all',
    data: { update: updateType },
    android: { priority: 'high' },
    apns: { 
      headers: { 'apns-priority': '10' },
      payload: { aps: { contentAvailable: true } }
    }
  });
}

// Usage
await sendUpdate('MYOFFERS_UPDATE');
```

---

## 🎯 Common Scenarios

### Scenario 1: Update Reward Image

```bash
# 1. Update image in backend CMS
# 2. Update database record
# 3. Send silent push
curl ... -d '{"to": "/topics/all", "data": {"update": "MYOFFERS_UPDATE"}}'
```

**Result:** Home page and My Rewards page auto-refresh within 500ms

### Scenario 2: Change Banner

```bash
# 1. Upload new banner to backend
# 2. Update facilities table
# 3. Send silent push
curl ... -d '{"to": "/topics/all", "data": {"update": "FACILITIES_UPDATE"}}'
```

**Result:** Home page banner updates immediately

### Scenario 3: Major App Update

```bash
# Use REFRESH_ALL to update everything
curl ... -d '{"to": "/topics/all", "data": {"update": "REFRESH_ALL"}}'
```

**Result:** All pages refresh their content

---

## ⚠️ Common Mistakes

| ❌ Don't Do This | ✅ Do This Instead |
|------------------|-------------------|
| Forget to cancel subscription | Always cancel in `dispose()` |
| Skip mounted check | Always check `if (!mounted) return;` |
| Use wrong item type | Check item type mapping table |
| Create multiple listeners | One listener per page instance |
| Block UI thread | Use async/await for data loading |

---

## 📊 Performance Targets

- **Push to UI**: < 500ms
- **Database Query**: < 100ms  
- **UI Rebuild**: < 50ms
- **Total**: < 650ms

---

## 🆘 Quick Fixes

**Problem:** Page doesn't refresh  
**Fix:** Check if page is listening for correct item type

**Problem:** App crashes  
**Fix:** Ensure subscription cancelled in dispose()

**Problem:** Old data shows  
**Fix:** Check database is actually updated

**Problem:** Multiple refreshes  
**Fix:** Check for duplicate listeners (look for multiple initState calls)

---

## 📚 Full Documentation

See [SILENT_PUSH_REFRESH.md](./SILENT_PUSH_REFRESH.md) for complete guide.

---

**Version:** 1.0.0  
**Last Updated:** January 28, 2026
