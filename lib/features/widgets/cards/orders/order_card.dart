import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/utils/values_via_data.dart';
import 'package:jai/features/screens/orders/order_details_screen.dart';
import 'package:jai/features/widgets/pop_ups/car_details_popup.dart';
import 'package:jai/features/widgets/pop_ups/change_status_popup.dart';

class OrderCard extends StatefulWidget {
  const OrderCard({super.key, this.isCar = false, required this.status});

  final String status;
  final bool isCar;

  @override
  State<OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<OrderCard> {
  DateTime? _combinedDateTime;
  late Timer _timer;
  Duration _timeRemaining = const Duration();

  DateTime _parseDateTime(String dateString, String timeString) {
    int hours = 0;
    int minutes = 0;
    if (timeString.contains(':')) {
      List<String> timeParts = timeString.split(':');
      hours = int.parse(timeParts[0]);
      minutes = int.parse(timeParts[1]);
    }

    List<String> dateParts = dateString.split('-');
    int year = int.parse(dateParts[0]);
    int month = int.parse(dateParts[1]);
    int day = int.parse(dateParts[2]);

    return DateTime(year, month, day, hours, minutes);
  }

  @override
  void initState() {
    super.initState();
    _combinedDateTime = _parseDateTime(
        DateFormat('y-MM-dd').format(DateTime.now()),
        '${DateTime.now().hour}:${DateTime.now().minute + 62}');
    _startCountdownTimer();
  }

  void _startCountdownTimer() {
    const oneSecond = Duration(seconds: 1);
    _timer = Timer.periodic(oneSecond, (timer) {
      setState(() {
        final now = DateTime.now();
        if (_combinedDateTime!.isAfter(now)) {
          _timeRemaining = _combinedDateTime!.difference(now);
        } else {
          _timer.cancel();
        }
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    TextStyle? textStyle = getStatusTextStyle(context, widget.status);
    final days = _timeRemaining.inDays;
    final hours = _timeRemaining.inHours % 24;
    final minutes = _timeRemaining.inMinutes % 60;
    final seconds = _timeRemaining.inSeconds % 60;
    return InkWell(
      onTap: () => Navigator.push(
          context,
          CupertinoPageRoute(
              builder: (_) => OrderDetailsScreen(status: widget.status))),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: textStyle?.color?.withOpacity(0.1),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Stack(
                  alignment: context.locale.languageCode == 'ar'
                      ? Alignment.topRight
                      : Alignment.topLeft,
                  children: [
                    SvgPicture.asset(
                      'food_icon'.toSvg,
                      height: 36,
                      width: 36,
                    ),
                    if (widget.isCar)
                      InkWell(
                        onTap: () => showDialog(
                            context: context,
                            builder: (_) => const CarDetailsPopUp()),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.secondary,
                            shape: BoxShape.circle,
                          ),
                          child: SvgPicture.asset('car'.toSvg),
                        ),
                      ),
                  ],
                ),
                16.pw,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${tr('order_number')}:',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w400),
                          ),
                          TextSpan(
                            text: ' 29',
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                    ),
                    5.ph,
                    InkWell(
                      onTap: widget.status == 'canceled' ||
                              widget.status == 'delivered' ||
                              widget.status == 'done'
                          ? null
                          : () => showDialog(
                              context: context,
                              builder: (_) => ChangeStatusPopUp(
                                    selectedOption: widget.status,
                                    options: const [
                                      'pending',
                                      'processing',
                                      'ready',
                                      'delivered',
                                      'cancel',
                                    ],
                                  )),
                      child: Row(
                        children: [
                          Text(
                            tr(widget.status),
                            style: textStyle?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                fontWeight: FontWeight.w700),
                          ),
                          if (widget.status != 'canceled' &&
                              widget.status != 'delivered') ...{
                            8.pw,
                            SvgPicture.asset(
                              'arrow_down'.toSvg,
                              color: textStyle?.color,
                            ),
                          },
                        ],
                      ),
                    ),
                    // Text(
                    //   tr(status),
                    //   style: textStyle?.copyWith(
                    //       fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    //       fontWeight: FontWeight.w700),
                    // ),
                  ],
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.status == 'processing')
                  Text.rich(
                    TextSpan(
                      children: [
                        //days == 0 && hours == 0 && minutes == 0 && seconds == 0
                        //                               ? ''.tr(context)
                        //                               :
                        TextSpan(
                          text:
                              '$hours ${tr('hour')} : $minutes ${tr('minute')} : $seconds ${tr('second')}',
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                  fontWeight: FontWeight.w700),
                        ),
                        // TextSpan(
                        //   text: ' ${tr('minutes')}',
                        //   style: Theme.of(context)
                        //       .textTheme
                        //       .bodyLarge
                        //       ?.copyWith(
                        //           fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        //           fontWeight: FontWeight.w400),
                        // ),
                      ],
                    ),
                  ),
                5.ph,
                Text(
                  '100 ${tr('rs')}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
