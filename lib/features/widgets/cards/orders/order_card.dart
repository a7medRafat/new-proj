import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/base/status_card.dart';

class OrderCard extends StatelessWidget {
  const OrderCard(
      {super.key,
      this.onTap,
      required this.status,
      required this.statusBackgroundColor,
      this.isHistory = false,
      this.isCarReceiving = false,
      this.statusTextStyle});

  final VoidCallback? onTap;
  final String status;
  final TextStyle? statusTextStyle;
  final Color statusBackgroundColor;
  final bool isHistory;
  final bool isCarReceiving;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Stack(
        alignment: context.locale.languageCode == 'ar'
            ? Alignment.centerRight
            : Alignment.centerLeft,
        children: [
          Container(
            margin: EdgeInsets.only(
              right: context.locale.languageCode == 'ar' ? 32 : 0,
              left: context.locale.languageCode == 'en' ? 32 : 0,
              bottom: 8,
            ),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withOpacity(0.02),
                  offset: const Offset(0, 0),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Row(
              children: [
                64.pw,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'لوريم إيبسوم نص شكلي',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            fontWeight: FontWeight.w400),
                        overflow: TextOverflow.ellipsis,
                      ),
                      4.ph,
                      Text(
                        '${tr('order_number')}: #100097',
                        style: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                fontWeight: FontWeight.w400),
                      ),
                      4.ph,
                      Text(
                        '06/11/2023 9.00 ${tr('am')}',
                        style: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                fontWeight: FontWeight.w400),
                      ),
                    ],
                  ),
                ),
                8.pw,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!isHistory) ...{
                      Row(
                        children: [
                          SvgPicture.asset('green_dot'.toSvg),
                          4.pw,
                          Text(
                            tr('processing'),
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      8.ph,
                    },
                    if (isHistory)
                      StatusCard(
                        title: status,
                        textStyle: statusTextStyle,
                        color: statusBackgroundColor,
                      ),
                  ],
                ),
                8.pw,
              ],
            ),
          ),
          Stack(
            alignment: context.locale.languageCode == 'ar'
                ? Alignment.topRight
                : Alignment.topLeft,
            children: [
              SizedBox(
                height: 84,
                width: 84,
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: Theme.of(context).scaffoldBackgroundColor,
                  child: Padding(
                    padding: const EdgeInsets.all(8), // Border radius
                    child: ClipOval(
                      child: Image.asset(
                        'food'.toImage,
                        height: 84,
                        width: 84,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),
                ),
              ),
              if (isCarReceiving)
                Container(
                  padding: const EdgeInsets.all(4),
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset('car_receiving'.toSvg),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
