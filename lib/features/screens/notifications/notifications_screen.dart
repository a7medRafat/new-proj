import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/notification/notification_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/features/widgets/cards/base/empty_widget.dart';
import 'package:jai/features/widgets/cards/notifications/notification_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // late List<NotificationCard> _notifications;

  @override
  void initState() {
    super.initState();
    _getData();
  }

  //_notifications = [
  //       NotificationCard(
  //           onDelete: (index) {
  //             _notifications
  //                 .removeWhere((notification) => notification.index == index);
  //             setState(() {});
  //           },
  //           index: 0,
  //           newNotification: true),
  //       NotificationCard(
  //           onDelete: (index) {
  //             _notifications
  //                 .removeWhere((notification) => notification.index == index);
  //             setState(() {});
  //           },
  //           index: 1,
  //           newNotification: true),
  //       NotificationCard(
  //         onDelete: (index) {
  //           _notifications
  //               .removeWhere((notification) => notification.index == index);
  //           setState(() {});
  //         },
  //         index: 2,
  //       ),
  //       NotificationCard(
  //         onDelete: (index) {
  //           _notifications
  //               .removeWhere((notification) => notification.index == index);
  //           setState(() {});
  //         },
  //         index: 3,
  //       ),
  //       NotificationCard(
  //         onDelete: (index) {
  //           _notifications
  //               .removeWhere((notification) => notification.index == index);
  //           setState(() {});
  //         },
  //         index: 4,
  //       ),
  //       NotificationCard(
  //         onDelete: (index) {
  //           _notifications
  //               .removeWhere((notification) => notification.index == index);
  //           setState(() {});
  //         },
  //         index: 5,
  //       ),
  //       NotificationCard(
  //         onDelete: (index) {
  //           _notifications
  //               .removeWhere((notification) => notification.index == index);
  //           setState(() {});
  //         },
  //         index: 6,
  //       ),
  //       NotificationCard(
  //         onDelete: (index) {
  //           _notifications
  //               .removeWhere((notification) => notification.index == index);
  //           setState(() {});
  //         },
  //         index: 7,
  //       ),
  //     ];

  _getData() async {
    final NotificationsCubit cubit = NotificationsCubit.get(context);
    cubit.getNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<NotificationsCubit, NotificationsStates>(
      listener: (context, state) {
        if (state is GetNotificationsErrorState) {
          showCustomSnackBar(state.error, context);
        }
      },
      builder: (context, state) {
        final cubit = NotificationsCubit.get(context);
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
            // actions: [
            //   if (cubit.notifications?.isNotEmpty ?? false)
            //     IconButton(
            //       onPressed: () => setState(() => cubit.notifications?.clear()),
            //       icon: SvgPicture.asset('delete'.toSvg),
            //     ),
            // ],
            elevation: 0,
          ),
          body: state is GetNotificationsLoadingState ||
                  state is DeleteNotificationLoadingState
              ? Center(
                  child: Platform.isAndroid
                      ? const CircularProgressIndicator()
                      : const CupertinoActivityIndicator(),
                )
              : cubit.notifications?.isEmpty ?? true
                  ? EmptyWidget(
                      title: tr('notifications_empty'),
                      assetPath: 'notification_empty'.toSvg,
                    )
                  : SlidableAutoCloseBehavior(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(
                            vertical: 20, horizontal: 16),
                        children: cubit.notifications
                                ?.map(
                                  (notification) =>
                                      BlocProvider<NotificationCubit>(
                                    create: (_) =>
                                        NotificationCubit(notification),
                                    child: NotificationCard(
                                      onDelete: cubit.deleteNotification,
                                    ),
                                  ),
                                )
                                .toList() ??
                            [],
                      ),
                    ),
        );
      },
    );
  }
}
