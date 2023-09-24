import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/utils/values_via_data.dart';

class StatusCard extends StatelessWidget {
  const StatusCard({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    TextStyle? textStyle = getStatusTextStyle(context, status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        color: textStyle?.color?.withOpacity(0.1),
      ),
      child: Row(
        children: [
          Text(
            tr(status),
            style: textStyle?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          if (status != 'canceled' &&
              status != 'delivered' &&
              status != 'done') ...{
            8.pw,
            SvgPicture.asset(
              'arrow_down'.toSvg,
              color: textStyle?.color,
            ),
          },
        ],
      ),
    );
  }
}
