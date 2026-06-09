import 'dart:async';
import 'package:flutter/material.dart';

/// Centralized service for notifying UI components about data refresh needs.
/// Replaces inefficient SharedPreferences polling with reactive streams.
class RefreshService {
  static final RefreshService _instance = RefreshService._internal();
  factory RefreshService() => _instance;
  RefreshService._internal();

  // Stream controller for refresh events
  final _refreshController = StreamController<RefreshEvent>.broadcast();

  /// Stream that widgets can listen to for refresh notifications
  Stream<RefreshEvent> get refreshStream => _refreshController.stream;

  /// Notify listeners that a specific item type needs refresh
  void notifyRefresh(int itemType, {String? source}) {
    _refreshController.add(RefreshEvent(
      itemType: itemType,
      source: source ?? 'unknown',
      timestamp: DateTime.now(),
    ));
  }

  /// Notify listeners that all data should be refreshed
  void notifyRefreshAll({String? source}) {
    _refreshController.add(RefreshEvent(
      itemType: -1, // -1 indicates refresh all
      source: source ?? 'unknown',
      timestamp: DateTime.now(),
    ));
  }

  /// Clean up resources
  void dispose() {
    _refreshController.close();
  }
}

/// Event class for refresh notifications
class RefreshEvent {
  final int itemType;
  final String source;
  final DateTime timestamp;

  RefreshEvent({
    required this.itemType,
    required this.source,
    required this.timestamp,
  });

  /// Check if this event is for a specific item type or all items
  bool appliesTo(int targetItemType) {
    return itemType == -1 || itemType == targetItemType;
  }

  @override
  String toString() => 'RefreshEvent(itemType: $itemType, source: $source)';
}

/// Mixin for StatefulWidgets that need to listen for refresh events
mixin RefreshListenerMixin<T extends StatefulWidget> on State<T> {
  StreamSubscription<RefreshEvent>? _refreshSubscription;

  /// Override this to specify which item types this widget cares about
  List<int> get refreshItemTypes => [];

  /// Override this to handle refresh events
  void onRefreshRequested(RefreshEvent event);

  @override
  void initState() {
    super.initState();
    _refreshSubscription = RefreshService().refreshStream.listen((event) {
      if (!mounted) return;
      
      // Check if this widget cares about this refresh event
      if (event.itemType == -1 || refreshItemTypes.contains(event.itemType)) {
        onRefreshRequested(event);
      }
    });
  }

  @override
  void dispose() {
    _refreshSubscription?.cancel();
    super.dispose();
  }
}
