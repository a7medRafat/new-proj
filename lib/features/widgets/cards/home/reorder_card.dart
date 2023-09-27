import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';

class ReorderCard extends StatelessWidget {
  const ReorderCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230.w,
      child: Stack(
        alignment: context.locale.languageCode == 'ar'
            ? Alignment.centerRight
            : Alignment.centerLeft,
        children: [
          Container(
            margin: EdgeInsets.only(
              right: context.locale.languageCode == 'ar' ? 32 : 0,
              left: context.locale.languageCode == 'en' ? 32 : 0,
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
                40.pw,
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
                      8.ph,
                      Row(
                        children: [
                          Text(
                            '100 ${tr('rs')}',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_SMALL,
                                    fontWeight: FontWeight.w700),
                          ),
                          16.pw,
                          SvgPicture.asset('clock'.toSvg),
                          4.pw,
                          Text(
                            '20 ${tr('minute')}',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                8.pw,
                IconContainer(
                  onTap: () {},
                  height: 22,
                  width: 22,
                  iconPath: 'plus'.toSvg,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                8.pw,
              ],
            ),
          ),
          SizedBox(
            height: 64,
            width: 64,
            child: CircleAvatar(
              radius: 56,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              child: Padding(
                padding: const EdgeInsets.all(8), // Border radius
                child: ClipOval(
                  child: Image.asset(
                    'food'.toImage,
                    height: 64,
                    width: 64,
                    fit: BoxFit.fill,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
