import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/utils.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({super.key, this.newNotification = true});

  final bool newNotification;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        border: Border.all(color: const Color(0xFFF5E9DD)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.asset(
              (newNotification ? 'sms-notification' : 'sms').toSvg),
          8.pw,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Order Confirmation",
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                ),
                4.ph,
                Text(
                  "The Order Has Been Successfully Confirmed",
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w300,
                      ),
                ),
                4.ph,
                Text(
                  "2 hours",
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                      ),
                ),
              ],
            ),
          ),
          if (newNotification) ...{
            8.pw,
            SvgPicture.asset('dot'.toSvg),
          },
        ],
      ),
    );
  }
}
