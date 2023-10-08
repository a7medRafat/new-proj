import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';
import 'package:share_plus/share_plus.dart';

class OrderDetailRestaurantWidget extends StatelessWidget {
  const OrderDetailRestaurantWidget({super.key});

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
              ],
            ),
          ],
        ),
        IconContainer(
          onTap: () => Share.share('check out my website https://example.com'),
          iconPath: 'share'.toSvg,
          height: 32,
          width: 32,
        ),
      ],
    );
  }
}
