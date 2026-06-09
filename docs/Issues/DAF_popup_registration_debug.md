# DAF "App data updated successfully" popup on registration – debug guide

When the 2|16 (DAF) update is received while the user is on registration HTML, the "App data updated successfully" popup should appear. If it does not, run the app in **debug** and watch the console for `[DAF_DEBUG]` logs to see where the flow stops.

## Log sequence (expected when working)

1. **rxp2_comms – getData**
   - `[DAF_DEBUG] getData: updateRecord=2|16 itemType=... invokeUpdates=true`  
     → Update record present and we're going to handle it.
   - If you see: `[DAF_DEBUG] getData: SKIP handleUpdateResponse (learning=='learning')`  
     → Insert is skipped because `updateRecordInitialSetup` is still `'learning'`.
   - If you see: `[DAF_DEBUG] getData: SKIP handleUpdateResponse (invokeUpdates=false)`  
     → Insert is skipped due to COMMINPROGRESS or initialCalls.

2. **rxp2_comms – handleUpdateResponse**
   - `[DAF_DEBUG] handleUpdateResponse: ITEM_DAF (2|16), calling getDeviceAppFeature then handleSilentPush`
   - `[DAF_DEBUG] handleUpdateResponse: handleSilentPush(2|16) completed`

3. **rxp2_comms – handleSilentPush**
   - `[DAF_DEBUG] handleSilentPush: writing UIMsgStack popupSource=SILENTPUSH_2|16`
   - `[DAF_DEBUG] handleSilentPush: writeUIMsgStackData result=<id or count>`

4. **rxp2_comms – UIMsgStackTable**
   - `[DAF_DEBUG] UIMsgStackTable.writeUIMsgStackData: INSERT popupSource=SILENTPUSH_2|16 id=...`  
     or  
   - `[DAF_DEBUG] UIMsgStackTable.writeUIMsgStackData: UPDATE popupSource=SILENTPUSH_2|16 count=...`

5. **wtlc – stream**
   - `[DAF_DEBUG] UIMsgStack stream emitted, list length: ...`
   - `[DAF_DEBUG] UIMsgStack top item: popupSource=SILENTPUSH_2|16 ...`
   - `[DAF_DEBUG] SILENTPUSH_ processing: updateRecordData=2|16 itemtype=... calling performBrowserPop`
   - `[DAF_DEBUG] Calling performBrowserPop(context, itemtype=...)`

6. **wtlc – performBrowserPop**
   - `[DAF_DEBUG] performBrowserPop: itemtype=... isRegistered=false browserView=MEMBER`
   - `[DAF_DEBUG] performBrowserPop: itemText=DEVICEAPPFEATURES ITEM_DAF text=... ITEM_MEMBER text=MEMBER`
   - `[DAF_DEBUG] performBrowserPop: ENTERING 239 popup branch (unregistered + DAF + MEMBER)`
   - `[DAF_DEBUG] performBrowserPop: showing 239 popup, popupContext.mounted=true`

If the popup still doesn’t show after "showing 239 popup", the problem is likely the dialog/popup implementation or overlay/navigator.

## How to interpret where it broke

| Last log you see | Likely cause |
|------------------|--------------|
| No DAF_DEBUG at all | DAF response path not run (e.g. no 2\|16 in H2, or different code path). |
| `getData: SKIP (learning=='learning')` | Insert never runs; clear or change `updateRecordInitialSetup` so handleUpdateResponse runs. |
| `getData: SKIP (invokeUpdates=false)` | Insert skipped due to COMMINPROGRESS / initialCalls. |
| handleSilentPush / writeUIMsgStackData logs, but no "UIMsgStack stream emitted" | Stream not subscribed or Drift watch not firing (e.g. listener not started when on registration). |
| "stream emitted" but no "SILENTPUSH_ processing" | Top item is not SILENTPUSH_ or list empty (e.g. wrong item or already consumed). |
| "Calling performBrowserPop" but no "ENTERING 239 popup branch" | Condition not met: check `performBrowserPop: did NOT enter 239 branch` log (isRegistered / itemText / browserView). |
| "ENTERING 239 popup branch" but no visible popup | Context/overlay/navigator issue; check "showing 239 popup, popupContext.mounted=?". |

## Removing the debug logs

Search for `[DAF_DEBUG]` in:

- `rxp2_comms`: `lib/commandcall/communicationapicall.dart`, `lib/common/common.dart`, `lib/database/tables/uimsgstacktable.dart`
- `wtlc`: `lib/custom-widget-tabs.widget.dart`, `lib/common/rxp2appspecific.dart`

Delete or comment out those debug lines when done.
