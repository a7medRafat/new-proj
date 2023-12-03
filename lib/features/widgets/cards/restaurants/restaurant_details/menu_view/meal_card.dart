import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/bottom_sheets/add_meal_to_cart_bottom_sheet.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';
import 'package:jai/models/meal_model.dart';

class MealCard extends StatelessWidget {
  const MealCard({super.key, required this.meal, this.onTap, this.onCartAdded});

  final Function(bool)? onCartAdded;
  final VoidCallback? onTap;
  final MealModel meal;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        final added = await showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (builder) =>
              AddMealToCartBottomSheet(context: context, meal: meal),
        );
        if (onCartAdded != null) onCartAdded!(added ?? false);
      },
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
                        meal.name ?? '',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            fontWeight: FontWeight.w400),
                        overflow: TextOverflow.ellipsis,
                      ),
                      4.ph,
                      Row(
                        children: [
                          SvgPicture.asset('clock'.toSvg),
                          4.pw,
                          Text(
                            '${meal.processingTime} ${tr('minute')}',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      4.ph,
                      Text(
                        '${meal.price} ${tr('rs')}',
                        style: Theme.of(context)
                            .textTheme
                            .labelMedium
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_SMALL,
                                fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                8.pw,
                IconContainer(
                  height: 22,
                  width: 22,
                  iconPath: 'plus'.toSvg,
                  color: Theme.of(context).colorScheme.secondary,
                ),
                8.pw,
              ],
            ),
          ),
          CachedNetworkImage(
            imageUrl: meal.imagePath ?? '',
            width: 88.w,
            height: 88.h,
            fit: BoxFit.cover,
            imageBuilder: (context, imageProvider) => CircleAvatar(
              radius: 56,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  image: DecorationImage(
                    image: imageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            progressIndicatorBuilder: (context, url, downloadProgress) =>
                const CupertinoActivityIndicator(),
            errorWidget: (context, url, error) => const Icon(Icons.error),
          ),
          // SizedBox(
          //   height: 84,
          //   width: 84,
          //   child: CircleAvatar(
          //     radius: 56,
          //     backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          //     child: Padding(
          //       padding: const EdgeInsets.all(8), // Border radius
          //       child: ClipOval(
          //         child: Image.asset(
          //           'food'.toImage,
          //           height: 84,
          //           width: 84,
          //           fit: BoxFit.fill,
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
