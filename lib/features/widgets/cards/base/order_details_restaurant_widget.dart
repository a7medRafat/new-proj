import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/bottom_sheets/rate_restaurant_bottom_sheet.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';

class OrderDetailRestaurantWidget extends StatelessWidget {
  const OrderDetailRestaurantWidget(
      {super.key, this.isHistory = false, this.onShare});

  final bool isHistory;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Image.asset('restaurant_circle'.toImage),
            8.pw,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'لوريم إيبسوم نص شكلي',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
                2.ph,
                Text(
                  'الرياض لوريم ابيسوم',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w400),
                ),
                if (isHistory)
                  TextButton(
                    onPressed: () => showModalBottomSheet(
                      context: context,
                      backgroundColor: Colors.transparent,
                      isScrollControlled: true,
                      builder: (builder) => const RateRestaurantBottomSheet(),
                    ),
                    child: Text(
                      tr('rate_store'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_SMALL,
                          fontWeight: FontWeight.w400),
                    ),
                  ),
              ],
            ),
          ],
        ),
        IconContainer(
          // onTap: () => Share.share('check out my website https://example.com'),
          onTap: onShare,
          iconPath: 'share'.toSvg,
          height: 32,
          width: 32,
        ),
      ],
    );
  }
}
