import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/models/cart_details_model.dart';

class OrderMealCard extends StatelessWidget {
  const OrderMealCard(
      {super.key, required this.orderDetail, this.languageCode});

  final String? languageCode;
  final CartDetails orderDetail;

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
              ? MealDesc(orderDetail: orderDetail)
              : MealDescScreenshot(orderDetail: orderDetail),
        ),
        CachedNetworkImage(
          imageUrl: orderDetail.meal?.imagePath ?? '',
          width: 70.w,
          height: 70.h,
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
        //
        // SizedBox(
        //   height: 64,
        //   width: 64,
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
    );
  }
}

class MealDesc extends StatelessWidget {
  const MealDesc({super.key, required this.orderDetail});

  final CartDetails orderDetail;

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
                orderDetail.meal?.name ?? '',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w400),
                overflow: TextOverflow.ellipsis,
              ),
              4.ph,
              Text(
                '${tr('quantity')}: ${orderDetail.quantity ?? 0}',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    fontWeight: FontWeight.w400),
              ),
              4.ph,
              ...?orderDetail.extras?.map(
                (extra) => Text(
                  extra.name ?? '',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      fontWeight: FontWeight.w400),
                ),
              ),
              // Text(
              //   tr('extra_chicken'),
              //   style: Theme.of(context).textTheme.displayMedium?.copyWith(
              //       fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
              //       fontWeight: FontWeight.w400),
              // ),
              // Text(
              //   tr('extra_cheese'),
              //   style: Theme.of(context).textTheme.displayMedium?.copyWith(
              //       fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
              //       fontWeight: FontWeight.w400),
              // ),
              // Text(
              //   tr('extra_meat'),
              //   style: Theme.of(context).textTheme.displayMedium?.copyWith(
              //       fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
              //       fontWeight: FontWeight.w400),
              // ),
            ],
          ),
        ),
        Text(
          '${orderDetail.price} ${tr('rs')}',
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
  const MealDescScreenshot({super.key, required this.orderDetail});

  final CartDetails orderDetail;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            64.pw,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  orderDetail.meal?.name ?? '',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w400),
                  overflow: TextOverflow.ellipsis,
                ),
                4.ph,
                Text(
                  '${tr('quantity')}: ${orderDetail.quantity ?? 0}',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      fontWeight: FontWeight.w400),
                ),
                4.ph,
                ...?orderDetail.extras?.map(
                  (extra) => Text(
                    extra.name ?? '',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                        fontWeight: FontWeight.w400),
                  ),
                ),
                // Text(
                //   tr('extra_chicken'),
                //   style: Theme.of(context).textTheme.displayMedium?.copyWith(
                //       fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                //       fontWeight: FontWeight.w400),
                // ),
                // Text(
                //   tr('extra_cheese'),
                //   style: Theme.of(context).textTheme.displayMedium?.copyWith(
                //       fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                //       fontWeight: FontWeight.w400),
                // ),
                // Text(
                //   tr('extra_meat'),
                //   style: Theme.of(context).textTheme.displayMedium?.copyWith(
                //       fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                //       fontWeight: FontWeight.w400),
                // ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            Text(
              '${orderDetail.price} ${tr('rs')}',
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
