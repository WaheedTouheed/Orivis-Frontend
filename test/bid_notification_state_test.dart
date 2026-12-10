import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:orivis_fyp/core/services/bids_state_service.dart';
import 'package:orivis_fyp/core/services/notifications_state_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'vendor bids and grower notifications are saved and available',
    () async {
      final bid = BidItem(
        id: 'vendor_bid_test',
        companyName: 'Al-Noor Traders',
        initials: 'AT',
        quantity: '4 tons',
        amount: 215000,
        status: 'Pending',
        listingId: 'listing_test',
      );
      final notification = NotificationItem(
        id: 'bid_notification_test',
        title: 'New bid received!',
        description: 'Al-Noor Traders placed a bid of PKR 215,000.',
        time: 'Just now',
        category: 'Bids',
        iconData: Icons.handshake_outlined,
      );

      await BidsStateService().addBid(bid);
      final notifications = NotificationsStateService();
      await notifications.clearAll();
      await notifications.addNotification(notification);

      expect(
        BidsStateService().bids.any((savedBid) => savedBid.id == bid.id),
        isTrue,
      );
      expect(notifications.notifications.single.id, notification.id);

      final prefs = await SharedPreferences.getInstance();
      final storedBids =
          jsonDecode(prefs.getString('orivis_bids_state')!) as List<dynamic>;
      expect(storedBids.any((storedBid) => storedBid['id'] == bid.id), isTrue);
      final storedNotifications = jsonDecode(
        prefs.getString('orivis_notifications_state')!,
      ) as List<dynamic>;
      final restored = NotificationItem.fromJson(
        Map<String, dynamic>.from(storedNotifications.single as Map),
      );
      expect(restored.id, notification.id);
      expect(restored.category, 'Bids');
      expect(restored.iconData.codePoint, Icons.handshake_outlined.codePoint);
    },
  );
}
