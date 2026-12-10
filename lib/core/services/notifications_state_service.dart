import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationItem {
  final String id;
  final String title;
  final String description;
  final String time;
  final String category;
  final IconData iconData;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.category,
    required this.iconData,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'time': time,
    'category': category,
    'iconCodePoint': iconData.codePoint,
    'isRead': isRead,
  };

  factory NotificationItem.fromJson(Map<String, dynamic> json) {
    return NotificationItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      time: json['time'] as String? ?? '',
      category: json['category'] as String? ?? 'System',
      iconData: _iconFromCodePoint(json['iconCodePoint'] as int?),
      isRead: json['isRead'] as bool? ?? false,
    );
  }

  static IconData _iconFromCodePoint(int? codePoint) {
    return switch (codePoint) {
      _ when codePoint == Icons.handshake_outlined.codePoint =>
        Icons.handshake_outlined,
      _ when codePoint == Icons.check_circle_outline.codePoint =>
        Icons.check_circle_outline,
      _ when codePoint == Icons.storefront_outlined.codePoint =>
        Icons.storefront_outlined,
      _ when codePoint == Icons.cancel_outlined.codePoint =>
        Icons.cancel_outlined,
      _ => Icons.notifications_outlined,
    };
  }
}

class NotificationsStateService extends ChangeNotifier {
  static final NotificationsStateService _instance =
      NotificationsStateService._internal();
  factory NotificationsStateService() => _instance;
  NotificationsStateService._internal() {
    _loadFuture = loadSavedState();
  }

  static const _storageKey = 'orivis_notifications_state';
  late final Future<void> _loadFuture;
  Future<void> _pendingSave = Future<void>.value();

  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: '1',
      title: 'New bid received!',
      description:
          'Al-Noor Traders placed a bid of PKR 182,000 for Kinnow Block A.',
      time: '5 minutes ago',
      category: 'Bids',
      iconData: Icons.handshake_outlined,
      isRead: false,
    ),
    NotificationItem(
      id: '2',
      title: 'Bid accepted successfully',
      description: "You accepted Madni Fruit Co.'s bid of PKR 176,500 for Kinnow Block A.",
      time: '1 hour ago',
      category: 'Bids',
      iconData: Icons.check_circle_outline,
      isRead: false,
    ),
  ];

  List<NotificationItem> get notifications => List.unmodifiable(_notifications);

  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadSavedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedNotifications = prefs.getString(_storageKey);
      if (savedNotifications != null) {
        final decoded = jsonDecode(savedNotifications) as List<dynamic>;
        _notifications
          ..clear()
          ..addAll(
            decoded.map(
              (item) => NotificationItem.fromJson(
                Map<String, dynamic>.from(item as Map),
              ),
            ),
          );
      }
    } catch (e) {
      debugPrint('Error loading notifications state: $e');
    }
    notifyListeners();
  }

  Future<void> _saveToStorage() {
    _pendingSave = _pendingSave.then((_) async {
      await _loadFuture;
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          _storageKey,
          jsonEncode(_notifications.map((item) => item.toJson()).toList()),
        );
      } catch (e) {
        debugPrint('Error saving notifications state: $e');
      }
    });
    return _pendingSave;
  }

  Future<void> addNotification(NotificationItem item) async {
    await _loadFuture;
    _notifications.insert(0, item);
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> markAllAsRead() async {
    await _loadFuture;
    for (var n in _notifications) {
      n.isRead = true;
    }
    await _saveToStorage();
    notifyListeners();
  }

  Future<void> markAsRead(String id) async {
    await _loadFuture;
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notifications[index].isRead = true;
      await _saveToStorage();
      notifyListeners();
    }
  }

  Future<void> clearAll() async {
    await _loadFuture;
    _notifications.clear();
    await _saveToStorage();
    notifyListeners();
  }
}
