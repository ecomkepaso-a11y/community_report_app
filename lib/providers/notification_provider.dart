import 'dart:async';
import 'package:flutter/material.dart';
import '../services/firestore_service.dart';

class NotificationProvider extends ChangeNotifier {
  bool _notificationsEnabled = true;
  final List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  String? _error;

  StreamSubscription<List<Map<String, dynamic>>>? _subscription;

  bool get notificationsEnabled => _notificationsEnabled;
  List<Map<String, dynamic>> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void toggleNotifications() {
    _notificationsEnabled = !_notificationsEnabled;
    notifyListeners();
  }

  void init(String userId) {
    _subscription?.cancel();
    _isLoading = true;
    _error = null;
    notifyListeners();

    _subscription = FirestoreService().getUserNotifications(userId).listen(
      (data) {
        _notifications
          ..clear()
          ..addAll(data);
        _isLoading = false;
        notifyListeners();
      },
      onError: (error) {
        _error = error.toString();
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<bool> markAsRead(String notificationId) async {
    final success =
        await FirestoreService().markNotificationAsRead(notificationId);
    if (success) {
      final index = _notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        _notifications[index]['isRead'] = true;
        notifyListeners();
      }
    }
    return success;
  }

  Future<void> markAllAsRead() async {
    final unread = _notifications.where((n) => !(n['isRead'] ?? true)).toList();
    for (final n in unread) {
      await markAsRead(n['id']);
    }
  }

  Future<bool> deleteNotification(String notificationId) async {
    final success = await FirestoreService().deleteNotification(notificationId);
    if (success) {
      _notifications.removeWhere((n) => n['id'] == notificationId);
      notifyListeners();
    }
    return success;
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
