# Flutter Project Issues

This document tracks known issues and architectural problems in the ksharks Flutter application.

---

## 1. State Management Not Properly Handled

**TODO ID:** STATE-01 | **Priority:** P1 | **Status:** 🔴 Open

**Problem:** Facing context issues throughout the application.

**Symptoms:**
- Context becoming invalid after async operations
- `!mounted` checks scattered throughout codebase
- BuildContext used after widget disposal
- Difficulty accessing state from different parts of the widget tree

**Root Cause:**
- Inconsistent state management approach
- Direct context passing through multiple layers
- Missing proper state management solution (Provider/Riverpod/Bloc not fully utilized)

**Recommended Fix:**
- Implement consistent state management pattern across the app
- Use `context.mounted` checks before async operations
- Consider using a global state management solution
- Avoid passing BuildContext through async gaps

---

## 2. Data Not Refreshing in Layout

**TODO ID:** STATE-02 | **Priority:** P1 | **Status:** 🔴 Open

**Problem:** When receiving push updates, service calls are invoked and data is updated in the device DB, but the data is not displayed in the UI.

**Symptoms:**
- Push notifications trigger data updates
- Database contains updated data
- UI shows stale/old data
- Manual refresh or app restart required to see updates

**Root Cause:**
- Architecture not managed correctly
- Missing reactive data flow from DB to UI
- No proper stream/listener setup for data changes
- UI not subscribed to data source changes

**Recommended Fix:**
- Implement reactive data streams from database to UI
- Use StreamBuilder or BlocBuilder to listen for data changes
- Ensure Bloc/Cubit emits new states when data changes
- Add proper data refresh triggers after push notification handling

---

## 3. App Running Mostly on Main Thread

**TODO ID:** PERF-01 | **Priority:** P2 | **Status:** 🔴 Open

**Problem:** App performance is low because most operations run on the main thread.

**Symptoms:**
- UI jank and stuttering
- Slow response to user interactions
- ANR (Application Not Responding) warnings
- Poor scrolling performance

**Root Cause:**
- Heavy computations on main/UI thread
- Database operations blocking UI
- Network calls not properly isolated
- Image processing on main thread

**Recommended Fix:**
- Use `compute()` for heavy computations
- Move database operations to isolates
- Ensure all network calls are properly async
- Use `flutter_isolate` for background processing
- Profile app with Flutter DevTools to identify bottlenecks

---

## 4. Controller-Based Navigation Not Handled

**TODO ID:** NAV-01 | **Priority:** P2 | **Status:** 🔴 Open

**Problem:** Screen navigation is handled manually - screens are added to the stack and displayed on top without proper controller management.

**Symptoms:**
- Deep navigation stacks
- Difficulty managing back navigation
- Memory leaks from unreleased screens
- Inconsistent navigation behavior
- Hard to implement deep linking

**Root Cause:**
- Manual `Navigator.push()` calls throughout codebase
- No centralized navigation controller
- PersistentNavBarNavigator used inconsistently
- No route management system

**Recommended Fix:**
- Implement a navigation service/controller
- Use named routes with `onGenerateRoute`
- Consider using `go_router` or `auto_route` package
- Centralize all navigation logic
- Implement proper route guards and redirects

---

## 5. setState Management - UI Refresh in Loop

**TODO ID:** STATE-03 | **Priority:** P1 | **Status:** 🔴 Open

**Problem:** UI refreshes in a loop due to improper setState management.

**Symptoms:**
- Infinite rebuild loops
- High CPU usage
- Battery drain
- Flickering UI elements
- Performance degradation over time

**Root Cause:**
- `setState()` called inside build methods
- State changes triggering more state changes
- Missing proper comparison before setState
- Rebuilding entire widget tree unnecessarily

**Recommended Fix:**
- Never call `setState()` inside `build()` method
- Use `const` constructors where possible
- Implement `shouldRebuild` logic
- Break down large widgets into smaller ones
- Use `ValueNotifier` or `ChangeNotifier` for granular updates
- Profile with Flutter DevTools to identify rebuild issues

---

## Priority Matrix

| Issue | Severity | Impact | Effort | Priority |
|-------|----------|--------|--------|----------|
| State Management | High | High | High | P1 |
| Data Not Refreshing | High | High | Medium | P1 |
| Main Thread Blocking | Medium | High | Medium | P2 |
| Navigation Controller | Medium | Medium | Medium | P2 |
| setState Loop | High | High | Low | P1 |

---

## Action Items

- [ ] Audit current state management usage across the app → **STATE-01**
- [ ] Implement reactive data flow for push notification updates → **STATE-02**
- [ ] Profile app performance and identify main thread bottlenecks → **PERF-01**
- [ ] Design and implement centralized navigation controller → **NAV-01**
- [ ] Review all `setState()` calls and fix loop issues → **STATE-03**
- [ ] Add Flutter DevTools profiling to CI/CD pipeline

---

## Cross-Reference

All issues in this document are tracked in **[TODO.md](./TODO.md)**:

| Issue | TODO ID | Week | Effort |
|-------|---------|------|--------|
| State Management | STATE-01 | Week 3 | 3-4 days |
| Data Not Refreshing | STATE-02 | Week 3 | 2-3 days |
| Main Thread Blocking | PERF-01 | Week 3 | 3-4 days |
| Navigation Controller | NAV-01 | Week 4 | 3-4 days |
| setState Loop | STATE-03 | Week 2 | 2 days |

---

*Last Updated: December 12, 2025*
