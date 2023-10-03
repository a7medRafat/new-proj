import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/notifications/notification_card.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<NotificationCard> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = [
      NotificationCard(
          onDelete: (index) {
            _notifications
                .removeWhere((notification) => notification.index == index);
            setState(() {});
          },
          index: 0,
          slidable: true,
          newNotification: true),
      NotificationCard(
          onDelete: (index) {
            _notifications
                .removeWhere((notification) => notification.index == index);
            setState(() {});
          },
          index: 1,
          newNotification: true),
      NotificationCard(
          onDelete: (index) {
            _notifications
                .removeWhere((notification) => notification.index == index);
            setState(() {});
          },
          index: 2,
          slidable: true),
      NotificationCard(
        onDelete: (index) {
          _notifications
              .removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        index: 3,
      ),
      NotificationCard(
          onDelete: (index) {
            _notifications
                .removeWhere((notification) => notification.index == index);
            setState(() {});
          },
          index: 4,
          slidable: true),
      NotificationCard(
        onDelete: (index) {
          _notifications
              .removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        index: 5,
      ),
      NotificationCard(
          onDelete: (index) {
            _notifications
                .removeWhere((notification) => notification.index == index);
            setState(() {});
          },
          index: 6,
          slidable: true),
      NotificationCard(
        onDelete: (index) {
          _notifications
              .removeWhere((notification) => notification.index == index);
          setState(() {});
        },
        index: 7,
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('notifications'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        actions: [
          if (_notifications.isNotEmpty)
            IconButton(
              onPressed: () => setState(() => _notifications.clear()),
              icon: SvgPicture.asset('delete'.toSvg),
            ),
        ],
        elevation: 0,
      ),
      body: _notifications.isEmpty
          ? const EmptyNotificationWidget()
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              children:
                  _notifications.map((notification) => notification).toList()),
    );
  }
}

class EmptyNotificationWidget extends StatelessWidget {
  const EmptyNotificationWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset('notification_empty'.toSvg),
          26.ph,
          Text(
            tr('notifications_empty'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
