import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/cubit/reservations/reservation_cubit.dart';
import 'package:jai/features/screens/more/my_orders/order_details_screen.dart';
import 'package:jai/features/screens/more/my_reservations/reservation_details_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/rate_app_bottom_sheet.dart';
import 'package:jai/models/notification_model.dart';
import 'package:jai/models/order_model.dart';
import 'package:jai/models/reservation_model.dart';
import 'package:vibration/vibration.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard(
      {required super.key,
      required this.onDelete,
      required this.openPopUp,
      required this.notification,
      required this.onUpdate});

  final Function(int?) onDelete;
  final Function() onUpdate;
  final VoidCallback openPopUp;
  final NotificationModel? notification;

  @override
  Widget build(BuildContext context) {
    return Slidable(
      endActionPane: ActionPane(
        motion: const BehindMotion(),
        children: [
          Expanded(
            child: InkWell(
              onTap: () async {
                if (await Vibration.hasVibrator() ?? false) {
                  Vibration.vibrate(duration: 100);
                }
                onDelete(notification?.id);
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
                    const SizedBox(height: 6),
                    Text(
                      tr('delete'),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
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
          if (notification?.read == false) {
            onUpdate();
          }
          switch (notification?.type) {
            case 1:
              Navigator.push(
                context,
                CupertinoPageRoute(
                  builder: (_) => BlocProvider<OrderCubit>(
                    create: (_) =>
                        OrderCubit(OrderModel(id: notification?.orderId)),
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
                        ReservationModel(id: notification?.orderId)),
                    child: ReservationDetailsScreen(
                        reservationId: notification?.orderId),
                  ),
                ),
              );
              break;

            case 8:
              showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (builder) => RateAppBottomSheet(
                        description: notification?.body,
                      ));
              break;
            default:
              openPopUp();
              break;
          }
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
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification?.title ?? '',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification?.body ?? '',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                            fontWeight: FontWeight.w400,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        SvgPicture.asset('time'.toSvg),
                        const SizedBox(width: 6),
                        Text(
                          notification?.date ?? '',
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
              if (!(notification?.read == true)) ...{
                const SizedBox(width: 8),
                SvgPicture.asset('new_notification'.toSvg),
              },
            ],
          ),
        ),
      ),
    );
  }
}
