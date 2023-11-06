import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class OrderMealCard extends StatelessWidget {
  const OrderMealCard({super.key, this.languageCode});

  final String? languageCode;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: (languageCode ?? context.locale.languageCode) == 'ar'
          ? Alignment.centerRight
          : Alignment.centerLeft,
      children: [
        Container(
          margin: EdgeInsets.only(
            right:
                (languageCode ?? context.locale.languageCode) == 'ar' ? 32 : 0,
            left:
                (languageCode ?? context.locale.languageCode) == 'en' ? 32 : 0,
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
          child: languageCode == null
              ? const MealDesc()
              : const MealDescScreenshot(),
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
                  height: 84,
                  width: 84,
                  fit: BoxFit.fill,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class MealDesc extends StatelessWidget {
  const MealDesc({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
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
                '${tr('quantity')}: 2',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    fontWeight: FontWeight.w400),
              ),
              4.ph,
              Text(
                tr('extra_chicken'),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    fontWeight: FontWeight.w400),
              ),
              Text(
                tr('extra_cheese'),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    fontWeight: FontWeight.w400),
              ),
              Text(
                tr('extra_meat'),
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    fontWeight: FontWeight.w400),
              ),
            ],
          ),
        ),
        Text(
          '100 ${tr('rs')}',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
        ),
        14.pw,
      ],
    );
  }
}

class MealDescScreenshot extends StatelessWidget {
  const MealDescScreenshot({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            64.pw,
            // Expanded(
            //   child: Column(
            //     crossAxisAlignment: CrossAxisAlignment.start,
            //     children: [
            //       Text(
            //         'لوريم إيبسوم نص شكلي',
            //         style: Theme.of(context).textTheme.labelLarge?.copyWith(
            //             fontSize: Dimensions.FONT_SIZE_SMALL,
            //             fontWeight: FontWeight.w400),
            //         overflow: TextOverflow.ellipsis,
            //       ),
            //       4.ph,
            //       Text(
            //         '${tr('quantity')}: 2',
            //         style: Theme.of(context)
            //             .textTheme
            //             .displayMedium
            //             ?.copyWith(
            //                 fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
            //                 fontWeight: FontWeight.w400),
            //       ),
            //       4.ph,
            //       Text(
            //         tr('extra_chicken'),
            //         style: Theme.of(context)
            //             .textTheme
            //             .displayMedium
            //             ?.copyWith(
            //                 fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
            //                 fontWeight: FontWeight.w400),
            //       ),
            //       Text(
            //         tr('extra_cheese'),
            //         style: Theme.of(context)
            //             .textTheme
            //             .displayMedium
            //             ?.copyWith(
            //                 fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
            //                 fontWeight: FontWeight.w400),
            //       ),
            //       Text(
            //         tr('extra_meat'),
            //         style: Theme.of(context)
            //             .textTheme
            //             .displayMedium
            //             ?.copyWith(
            //                 fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
            //                 fontWeight: FontWeight.w400),
            //       ),
            //     ],
            //   ),
            // ),
            Column(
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
                  '${tr('quantity')}: 2',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      fontWeight: FontWeight.w400),
                ),
                4.ph,
                Text(
                  tr('extra_chicken'),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      fontWeight: FontWeight.w400),
                ),
                Text(
                  tr('extra_cheese'),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      fontWeight: FontWeight.w400),
                ),
                Text(
                  tr('extra_meat'),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Text(
              '100 ${tr('rs')}',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_SMALL,
                  fontWeight: FontWeight.w400),
            ),
            14.pw,
          ],
        ),
      ],
    );
  }
}
