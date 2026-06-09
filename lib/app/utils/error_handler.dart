import 'dart:async';
import 'package:flutter/foundation.dart';

/// Centralized error handling utility for the app.
/// Provides consistent error logging, reporting, and user-friendly messages.
class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();
  factory ErrorHandler() => _instance;
  ErrorHandler._internal();

  /// Log an error with optional stack trace
  void logError(String message, {Object? error, StackTrace? stackTrace, String? context}) {
    final contextStr = context != null ? '[$context] ' : '';
    
    if (kDebugMode) {
      debugPrint('❌ ${contextStr}ERROR: $message');
      if (error != null) {
        debugPrint('   Exception: $error');
      }
      if (stackTrace != null) {
        debugPrint('   StackTrace: $stackTrace');
      }
    }
    
    // TODO: Add crash reporting service integration (e.g., Firebase Crashlytics)
    // _reportToCrashlytics(message, error, stackTrace);
  }

  /// Log a warning
  void logWarning(String message, {String? context}) {
    final contextStr = context != null ? '[$context] ' : '';
    if (kDebugMode) {
      debugPrint('⚠️ ${contextStr}WARNING: $message');
    }
  }

  /// Log info message
  void logInfo(String message, {String? context}) {
    final contextStr = context != null ? '[$context] ' : '';
    if (kDebugMode) {
      debugPrint('ℹ️ ${contextStr}INFO: $message');
    }
  }

  /// Wrap an async operation with error handling
  Future<T?> runSafe<T>(
    Future<T> Function() operation, {
    String? context,
    T? defaultValue,
    void Function(Object error, StackTrace stackTrace)? onError,
  }) async {
    try {
      return await operation();
    } catch (e, st) {
      logError('Operation failed', error: e, stackTrace: st, context: context);
      onError?.call(e, st);
      return defaultValue;
    }
  }

  /// Wrap a sync operation with error handling
  T? runSafeSync<T>(
    T Function() operation, {
    String? context,
    T? defaultValue,
    void Function(Object error, StackTrace stackTrace)? onError,
  }) {
    try {
      return operation();
    } catch (e, st) {
      logError('Sync operation failed', error: e, stackTrace: st, context: context);
      onError?.call(e, st);
      return defaultValue;
    }
  }

  /// Get user-friendly error message from error code
  static String getUserFriendlyMessage(String? errorCode) {
    switch (errorCode) {
      case '100':
        return 'No internet connection. Please check your network settings.';
      case '101':
        return 'Server is temporarily unavailable. Please try again later.';
      case '102':
        return 'Request timed out. Please try again.';
      case '103':
        return 'Invalid request. Please contact support.';
      case '401':
        return 'Session expired. Please log in again.';
      case '403':
        return 'Access denied. You do not have permission for this action.';
      case '404':
        return 'Resource not found.';
      case '500':
        return 'Server error. Please try again later.';
      default:
        return 'An unexpected error occurred. Please try again.';
    }
  }
}

/// Extension for easier error handling on Futures
extension FutureSafeExtension<T> on Future<T> {
  /// Execute future with error handling, returning null on error
  Future<T?> safe({String? context, T? defaultValue}) async {
    try {
      return await this;
    } catch (e, st) {
      ErrorHandler().logError('Future failed', error: e, stackTrace: st, context: context);
      return defaultValue;
    }
  }
}

/// Mixin for widgets that need error handling
mixin ErrorHandlerMixin {
  ErrorHandler get errorHandler => ErrorHandler();

  /// Safely execute an async operation
  Future<T?> safeAsync<T>(
    Future<T> Function() operation, {
    String? context,
    T? defaultValue,
  }) {
    return errorHandler.runSafe(operation, context: context, defaultValue: defaultValue);
  }
}
