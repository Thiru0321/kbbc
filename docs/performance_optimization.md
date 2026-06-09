# MyWallet Performance Optimization

## Date: January 22, 2026

## Problem
MyWallet page was loading significantly slower than What's On page due to sequential data loading.

## Root Cause Analysis

### Before Optimization (Sequential Loading)
The `myrewards.dart` `initState()` method was executing 4 independent operations sequentially:

```dart
getMyRewardsCall(itemType);  // Wait for API call
getMyRewards(itemType);      // Wait for another API call
getErrorText('245');         // Wait for DB query
_loadFeatureFlags();         // Wait for 8 feature checks
```

Additionally, `_loadFeatureFlags()` itself had **8 sequential awaits**:
- `isRegistered()` - DB query
- 4x `isAppFeatureEnabled()` - SharedPreferences reads
- 4x `isAppFeatureValue()` - SharedPreferences reads

**Total sequential operations: 12 awaits**

### Performance Impact
- **What's On**: 1 API call → render (fast)
- **MyWallet**: 12 sequential async operations (slow)
- **Estimated delay**: 3-5 seconds depending on network/device

## Solution: Parallel Execution

### Optimization 1: Parallelize initState()
Changed 4 sequential calls to run in parallel using `Future.wait()`:

```dart
@override
void initState() {
  super.initState();
  // PERFORMANCE: Run all independent data loads in parallel
  Future.wait([
    getMyRewardsCall(itemType),
    getMyRewards(itemType),
    getErrorText('245'),
    _loadFeatureFlags(),
  ]).catchError((error) {
    debugPrint('Error in parallel init: $error');
  });
  RXP2AppSpecific.browserViewContext = null;
}
```

### Optimization 2: Parallelize _loadFeatureFlags()
Changed 9 sequential awaits to single parallel batch:

```dart
// Run all independent feature checks in parallel (9 async calls -> 1 batch)
final results = await Future.wait([
  Common.userInfoTable.isRegistered(),
  RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_ENABLEPOINTS),
  RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_ENABLEPATRONWALLET),
  RXP2AppSpecific.isTierDistanceOptionEnabled(),
  RXP2AppSpecific.isAppFeatureValue(DeviceAppFeatures.DAF_ENABLEPOINTS),
  RXP2AppSpecific.isAppFeatureValue(DeviceAppFeatures.DAF_ENABLEPATRONWALLET),
  RXP2AppSpecific.isAppFeatureValue(DeviceAppFeatures.DAF_PATRONTIER),
  RXP2AppSpecific.isAppFeatureValue(DeviceAppFeatures.DAF_SHOWTOTALPOINTS),
  RXP2AppSpecific.isAppFeatureEnabled(DeviceAppFeatures.DAF_SHOWTOTALPOINTS),
]);

// Unpack results
final registered = results[0] as bool;
final enablePoints = results[1] as bool;
// ... etc
```

## Expected Performance Improvement

### Before:
- **Time**: Sum of all 12 operations (worst case)
- **Example**: 200ms + 150ms + 50ms + (8 × 30ms) = 640ms minimum

### After:
- **Time**: Max of longest operation in each batch
- **Example**: max(200ms, 150ms, 50ms, 240ms) = 240ms
- **Speedup**: ~2.7x faster (or more depending on network latency)

### Real-World Impact:
- ✅ MyWallet should now load as fast as What's On
- ✅ Better user experience - no perceived delay
- ✅ More responsive tab switching

## Technical Notes

### Why This is Safe:
1. **All operations are independent** - no data dependencies between them
2. **Error handling preserved** - `catchError()` catches any failures
3. **State updates still sequential** - `setState()` still happens after all data loads
4. **Mounted checks preserved** - widget lifecycle safety maintained

### Data Flow:
```
initState() triggers:
├─ Parallel Batch (Future.wait):
│  ├─ getMyRewardsCall() ─────┐
│  ├─ getMyRewards() ──────────┤
│  ├─ getErrorText() ───────────┤──→ All complete together
│  └─ _loadFeatureFlags() ─────┘     (wait for slowest)
│     └─ Internal parallel batch:
│        ├─ 9 feature checks ───┐
│        └─ All complete ────────┘──→ setState()
└─ UI renders with all data
```

## Files Modified
- `/Users/vish/Documents/Experiments/Clubapp/wtlc/lib/app/presentation/facilities/myrewards.dart`
  - Lines 102-118: `initState()` parallelization
  - Lines 114-168: `_loadFeatureFlags()` parallelization

## Testing Recommendations
1. Test MyWallet loading speed vs What's On
2. Test with slow network (use network throttling)
3. Test error scenarios (offline mode)
4. Verify all wallet sections still display correctly
5. Check that feature flags are properly loaded

## Future Optimization Opportunities
1. Consider caching feature flags (they rarely change)
2. Add loading states for progressive rendering
3. Implement optimistic UI updates
4. Consider lazy-loading wallet sections
