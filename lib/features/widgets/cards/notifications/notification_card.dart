import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/notification/notification_cubit.dart';
import 'package:jai/cubit/notification/notifications_cubit.dart';
import 'package:jai/cubit/notification/notifications_states.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/cubit/reservations/reservation_cubit.dart';
import 'package:jai/features/screens/more/my_orders/order_details_screen.dart';
import 'package:jai/features/screens/more/my_reservations/reservation_details_screen.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/order_model.dart';
import 'package:jai/models/reservation_model.dart';
import 'package:vibration/vibration.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard(
      {required super.key, required this.onDelete, required this.openPopUp});

  final Function(int) onDelete;
  final VoidCallback openPopUp;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationCubit, NotificationsStates>(
        builder: (context, state) {
      final cubit = NotificationCubit.get(context);
      final notification = cubit.notification;

      return Slidable(
        key: ValueKey(notification.id.toString()),
        endActionPane: ActionPane(
          motion: const BehindMotion(),
          children: [
            Expanded(
              child: InkWell(
                onTap: () async {
                  if (await Vibration.hasVibrator() ?? false) {
                    Vibration.vibrate(duration: 100);
                  }
                  onDelete(notification.id!);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        'delete'.toSvg,
                        color: Theme.of(context).cardColor,
                      ),
                      6.ph,
                      Text(
                        tr('delete'),
                        style: Theme.of(context)
                            .textTheme
                            .displaySmall
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        child: InkWell(
          onTap: () async {
            switch (notification.type) {
              case 1:
                Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (_) => BlocProvider<OrderCubit>(
                      create: (_) =>
                          OrderCubit(OrderModel(id: notification.orderId)),
                      child: const OrderDetailsScreen(),
                    ),
                  ),
                );
                break;

              case 2:
                Navigator.push(
                  context,
                  CupertinoPageRoute(
                    builder: (_) => BlocProvider<ReservationCubit>(
                      create: (_) => ReservationCubit(
                          ReservationModel(id: notification.orderId)),
                      child: const ReservationDetailsScreen(),
                    ),
                  ),
                );
                break;

              // Add other cases if needed
              case 3:
                openPopUp();
                break;

              default:
                showCustomSnackBar(
                  'Notification type: ${notification.type}',
                  context,
                  isError: false,
                );
                break;
            }
            final notificationsCubit = NotificationsCubit.get(context);

            bool isRead = await cubit.readNotification();
            notificationsCubit.updateReadStatus(notification.id!, isRead);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SvgPicture.asset('notification_logo'.toSvg),
                8.pw,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.title ?? '',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      4.ph,
                      Text(
                        notification.body ?? '',
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                              fontWeight: FontWeight.w400,
                            ),
                      ),
                      4.ph,
                      Row(
                        children: [
                          SvgPicture.asset('time'.toSvg),
                          6.pw,
                          Text(
                            notification.date ?? '',
                            textDirection: TextDirection.ltr,
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (!(notification.read ?? false)) ...{
                  8.pw,
                  SvgPicture.asset('new_notification'.toSvg),
                },
              ],
            ),
          ),
        ),
      );
    });
  }
}
