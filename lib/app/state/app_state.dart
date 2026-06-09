import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:rxp2_common/rxcommon.dart';

/// Centralized application state management.
/// 
/// This class encapsulates global application state that was previously
/// scattered across static variables. It provides a singleton instance
/// for backward compatibility while enabling future migration to proper
/// state management (e.g., Riverpod, Provider).
/// 
/// Usage:
/// ```dart
/// // Access via singleton
/// AppState.instance.analytics
/// 
/// // Or via static getter for backward compatibility
/// AppState.analytics
/// ```
class AppState {
  // Singleton instance
  static final AppState _instance = AppState._internal();
  static AppState get instance => _instance;
  
  AppState._internal();

  // ============================================
  // UI State
  // ============================================
  
  /// Prevents multiple rapid clicks on buttons
  bool isClickDisabled = false;
  
  /// Single click guard for specific interactions
  bool singleClick = true;
  
  /// Controls popup visibility state
  bool showPopup = false;

  // ============================================
  // Firebase
  // ============================================
  
  /// Firebase Analytics instance - initialized in main.dart
  FirebaseAnalytics? _analytics;
  
  FirebaseAnalytics get analytics {
    if (_analytics == null) {
      throw StateError('AppState.analytics not initialized. Call initAnalytics() first.');
    }
    return _analytics!;
  }
  
  void initAnalytics(FirebaseAnalytics analytics) {
    _analytics = analytics;
  }
  
  bool get isAnalyticsInitialized => _analytics != null;

  // ============================================
  // Stream Listeners (prevent duplicate subscriptions)
  // ============================================
  
  /// Tracks if UIMsgStack stream listener is active
  bool uiMsgStackStreamListener = false;
  
  /// Tracks if dynamic link stream listener is active
  bool dynamicLinkStreamListener = false;
  
  /// Secondary dynamic link stream listener flag
  bool dynamicLinkStreamListener1 = false;

  // ============================================
  // Data Streams
  // ============================================
  
  /// Stream of UI message stack data for notifications
  Stream<List<UIMsgStackData>> get dataStream => 
      Common.uiMsgstackTable.watchUIMsgStackData();

  // ============================================
  // Static accessors for backward compatibility
  // ============================================
  
  /// @deprecated Use AppState.instance.isClickDisabled instead
  static bool get staticIsClickDisabled => _instance.isClickDisabled;
  static set staticIsClickDisabled(bool value) => _instance.isClickDisabled = value;
  
  /// @deprecated Use AppState.instance.singleClick instead
  static bool get staticSingleClick => _instance.singleClick;
  static set staticSingleClick(bool value) => _instance.singleClick = value;
  
  /// @deprecated Use AppState.instance.showPopup instead
  static bool get staticShowPopup => _instance.showPopup;
  static set staticShowPopup(bool value) => _instance.showPopup = value;

  // ============================================
  // Reset methods for testing
  // ============================================
  
  /// Resets UI state flags to defaults
  void resetUIState() {
    isClickDisabled = false;
    singleClick = true;
    showPopup = false;
  }
  
  /// Resets stream listener flags
  void resetStreamListeners() {
    uiMsgStackStreamListener = false;
    dynamicLinkStreamListener = false;
    dynamicLinkStreamListener1 = false;
  }
}
