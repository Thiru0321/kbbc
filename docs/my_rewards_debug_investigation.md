# My Rewards Data Flow Debug - Investigation

**Date:** January 23, 2026  
**Issue:** My Rewards section not showing on home page despite server data available

---

## 🔍 Root Cause Analysis

### Problem
The "My Rewards" section visibility is controlled by:
```dart
Visibility(
  visible: isTicketDataAvailable,  // ← This returns FALSE
  child: MyRewardsWidget(...)
)
```

### Why `isTicketDataAvailable` Returns FALSE

The method checks the **local database**, not the server:

```dart
// ticketcomptable.dart
Future<bool> isTicketDataAvailable(bool withGame) async {
  List<TicketCompData> res = await getTicketCompData();  // Reads from LOCAL DB
  
  List<TicketCompData> nonGameData =
      res.where((item) => item.compType != "GAME").toList();
  
  return nonGameData.isNotEmpty;  // Returns FALSE if DB is empty
}
```

**Issue:** Server has data, but **local `TicketComp` database table is empty**.

---

## 📊 Data Flow

```
1. Home Page initState()
   ↓
2. getMyOffer(ITEM_MYOFFERS)  
   ↓
3. Checks: updateRecordInitialSetup key + isRegistered
   ↓
4. IF conditions pass → ItemBloc.add(ItemFetched(...))
   ↓
5. ItemBloc → GetItem.execute()
   ↓
6. ItemRepository → ItemDataSource.getItem()
   ↓
7. Item.performCommand_502()  [502 API CALL]
   ↓
8. parse Response → parseTicket() 
   ↓
9. insertOrUpdateTicketCompData() [SAVES TO DB]
   ↓
10. isTicketDataAvailable() checks DB
```

---

## 🐛 Potential Failure Points

### 1. **getMyOffer() Not Calling API**

**Check:**
```dart
// home_page.dart line 1061
if (prefs.containsKey("updateRecordInitialSetup") == false) {
  if (await Common.userInfoTable.isRegistered()) {
    context.read<ItemBloc>().add(ItemFetched(itemType, await item()));
  }
}
```

**Debug Logging Added:**
- ✅ Logs if API call is skipped
- ✅ Shows registration status
- ✅ Shows updateRecordInitialSetup key status

### 2. **502 API Not Returning Data**

**Location:** `rxp2_comms/lib/commandcall/itemdatasource.dart`

**Debug Logging Added:**
- ✅ Logs XML request
- ✅ Logs response errorCode
- ✅ Logs if server returns data

### 3. **parseTicket() Not Being Called**

**Debug Logging Added:**
```dart
debugPrint('🎫 parseTicket called with appItemtype: $appItemtype');
debugPrint('🎫 Items data length: ${items.length}');
debugPrint('🎫 Number of ticket records: ${ticketRecordsList.length}');
```

### 4. **Data Not Being Saved to Database**

**Debug Logging Added:**
```dart
debugPrint('💾 Saving ticket to DB:');
debugPrint('   - transactionID: $transactionID');
debugPrint('   - contestName: $contestName');
debugPrint('   - compType: $compType');
debugPrint('   - actionType: $actionType');
debugPrint('✅ Ticket saved successfully to database');
```

---

## 📝 Debug Logs to Check

When you restart the app, look for these in the console:

### **Expected Happy Path:**
```
🔍 getMyOffer called:
  - itemType: 2
  - hasUpdateKey: false
  - isRegistered: true
✅ Calling ItemBloc to fetch rewards...

502 XML String performCommand_502 ...
ErrorCode:0
SUCCESS

🎫 parseTicket called with appItemtype: MYOFFERS
🎫 Items data length: 1234
🎫 Number of ticket records: 5

💾 Saving ticket to DB:
   - transactionID: TX12345
   - contestName: Test Reward
   - compType: TICKETS
   - actionType: CLAIM
✅ Ticket saved successfully to database
```

### **If API Not Called:**
```
❌ updateRecordInitialSetup key exists, skipping rewards fetch
OR
❌ User not registered, skipping rewards fetch
```

### **If No Data:**
```
🎫 Items data length: 0
⚠️  parseTicket: items string is empty!
```

---

## 🔧 Files Modified (Debug Logging)

1. **`wtlc/lib/app/presentation/home/view/home_page.dart`**
   - Added logging to `getMyOffer()` method
   - Shows API call decision logic

2. **`rxp2_comms/lib/commandcall/itemdatasource.dart`**
   - Added logging to `parseTicket()` method  
   - Shows data parsing and database saves

---

## ✅ Next Steps

1. **Launch the app** with debug console open
2. **Check the logs** for the above messages
3. **Identify which step is failing:**
   - If no logs appear → API not being called
   - If logs show empty data → Server not sending rewards
   - If logs show data but DB empty → Database save failing

4. **Share the logs** to identify exact failure point

---

## 🎯 Quick Tests

### Test 1: Force API Call
```dart
// Temporarily remove the condition check
// In home_page.dart getMyOffer()
if (await Common.userInfoTable.isRegistered()) {
  context.read<ItemBloc>().add(ItemFetched(itemType, await item()));
}
```

### Test 2: Check Database Directly
```dart
// Add this anywhere in home_page.dart
List<TicketCompData> dbData = await Common.ticketCompTable.getTicketCompData();
debugPrint('📊 Database has ${dbData.length} rewards');
for (var item in dbData) {
  debugPrint('  - ${item.contestName} (${item.compType})');
}
```

### Test 3: Check Server Response
- Look for `502 XML String performCommand_502` in logs
- Check if `errorCode:0` appears
- Check if `parseTicket` is called

---

## 📌 Summary

The issue is a **data flow break** somewhere between:
1. API call trigger
2. Server response
3. Data parsing
4. Database storage
5. UI visibility check

Debug logs will identify the exact break point.
