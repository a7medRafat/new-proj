import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/meals/meal_cubit.dart';
import 'package:jai/features/widgets/bottom_sheets/add_meal_to_cart_bottom_sheet.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';
import 'package:jai/models/meal_model.dart';

class MealCard extends StatefulWidget {
  const MealCard({super.key, this.onTap, required this.meal});

  final MealModel meal;
  final VoidCallback? onTap;

  @override
  State<MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<MealCard> {
  @override
  Widget build(BuildContext context) {
    final MealCubit mealCubit = MealCubit.get(context);
    return InkWell(
      onTap: () async {
        showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (builder) => BlocProvider<MealCubit>.value(
              value: mealCubit,
              child: AddMealToCartBottomSheet(
                context: context,
                fromCart: false,
                onUpdate: (_) {},
                quantity: 1,
                mealId: widget.meal.id!,
                branchId: widget.meal.branchId!,
                isFavorite: widget.meal.favorite ?? false,
                mealCategoryId: widget.meal.mealCategoryId!,
              )),
        );
      },
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          Container(
            margin: EdgeInsetsDirectional.fromSTEB(32, 0, 0, 0),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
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
                const SizedBox(width: 68),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.meal.name ?? '',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            fontWeight: FontWeight.w400),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SvgPicture.asset('clock'.toSvg),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.meal.processingTime} ${tr('minute')}',
                            style: Theme.of(context)
                                .textTheme
                                .displayMedium
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            '${widget.meal.price} ${tr('rs')}',
                            style: (widget.meal.offerPrice ?? 0) > 0
                                ? Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                        fontWeight: FontWeight.w700,
                                        decoration: TextDecoration.lineThrough)
                                : Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_SMALL,
                                        fontWeight: FontWeight.w700),
                          ),
                          if ((widget.meal.offerPrice ?? 0) > 0) ...{
                            const SizedBox(width: 4),
                            Text(
                              '${widget.meal.offerPrice} ${tr('rs')}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_SMALL,
                                      fontWeight: FontWeight.w700),
                            ),
                          }
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconContainer(
                  height: 22,
                  width: 22,
                  iconPath: 'plus'.toSvg,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          CachedNetworkImage(
            imageUrl: widget.meal.imagePath ?? '',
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
        ],
      ),
    );
  }
}
