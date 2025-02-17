// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:jai/core/utils/colors.dart';
// import 'package:jai/core/utils/dimensions.dart';
// import 'package:jai/core/widgets/app_progress_bar.dart';
// import 'package:jai/models/cart_details_model.dart';
// import 'package:quiver/strings.dart';

// class OrderMealCard extends StatelessWidget {
//   const OrderMealCard(
//       {required super.key, required this.orderDetail, this.languageCode});

//   final String? languageCode;
//   final CartDetails orderDetail;

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       alignment: AlignmentDirectional.centerStart,
//       children: [
//         Container(
//           margin: const EdgeInsetsDirectional.only(
//             start: 32,
//             bottom: 8,
//           ),
//           padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(8),
//             color: Theme.of(context).cardColor,
//             boxShadow: [
//               BoxShadow(
//                 color: Theme.of(context).shadowColor.withValues(alpha: 0.02),
//                 offset: const Offset(0, 0),
//                 blurRadius: 4,
//               ),
//             ],
//           ),
//           child: languageCode == null
//               ? MealDesc(orderDetail: orderDetail)
//               : MealDescScreenshot(orderDetail: orderDetail),
//         ),
//         CachedNetworkImage(
//           imageUrl: orderDetail.meal?.imagePath ?? '',
//           width: 70.w,
//           height: 70.h,
//           imageBuilder: (context, imageProvider) => CircleAvatar(
//             radius: 35,
//             backgroundColor: ColorsManager.scaffoldBackgroundColor,
//             backgroundImage: imageProvider,
//           ),
//           placeholder: (context, url) => AppProgressBar(),
//           errorWidget: (context, url, error) => CircleAvatar(
//             radius: 35,
//             backgroundColor: ColorsManager.grayColor,
//             child: const Icon(Icons.error, color: ColorsManager.bodyLargeColor),
//           ),
//         ),
//       ],
//     );
//   }
// }

// class MealDesc extends StatelessWidget {
//   const MealDesc({super.key, required this.orderDetail});

//   final CartDetails orderDetail;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         const SizedBox(width: 64),
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 (orderDetail.meal?.name ?? ''),
//                 style: Theme.of(context).textTheme.labelLarge?.copyWith(
//                     fontSize: Dimensions.FONT_SIZE_SMALL,
//                     fontWeight: FontWeight.w400),
//                 overflow: TextOverflow.ellipsis,
//               ),
//               const SizedBox(height: 4),
//               Text(
//                 '${tr('quantity')}: ${orderDetail.quantity ?? 0}',
//                 style: Theme.of(context).textTheme.displayMedium?.copyWith(
//                     fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
//                     fontWeight: FontWeight.w400),
//               ),
//               const SizedBox(height: 4),
//               ...?orderDetail.extras?.map(
//                 (extra) => Text(
//                   extra.name ?? '',
//                   style: Theme.of(context).textTheme.displayMedium?.copyWith(
//                       fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
//                       fontWeight: FontWeight.w400),
//                 ),
//               ),
//               if (isNotBlank(orderDetail.notes))
//                 Text(
//                   orderDetail.notes ?? '',
//                   style: Theme.of(context).textTheme.labelLarge?.copyWith(
//                       fontSize: Dimensions.FONT_SIZE_SMALL,
//                       fontWeight: FontWeight.w700),
//                 ),
//             ],
//           ),
//         ),
//         const SizedBox(width: 8),
//         Text(
//           '${orderDetail.price} ${tr('rs')}',
//           style: Theme.of(context).textTheme.labelLarge?.copyWith(
//               fontSize: Dimensions.FONT_SIZE_SMALL,
//               fontWeight: FontWeight.w400),
//         ),
//       ],
//     );
//   }
// }

// class MealDescScreenshot extends StatelessWidget {
//   const MealDescScreenshot({super.key, required this.orderDetail});

//   final CartDetails orderDetail;

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             const SizedBox(
//               width: 60,
//             ),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   orderDetail.meal?.name ?? '',
//                   style: Theme.of(context).textTheme.labelLarge?.copyWith(
//                       fontSize: Dimensions.FONT_SIZE_SMALL,
//                       fontWeight: FontWeight.w400),
//                   overflow: TextOverflow.ellipsis,
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   '${tr('quantity')}: ${orderDetail.quantity ?? 0}',
//                   style: Theme.of(context).textTheme.displayMedium?.copyWith(
//                       fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
//                       fontWeight: FontWeight.w400),
//                 ),
//                 const SizedBox(height: 4),
//                 ...?orderDetail.extras?.map(
//                   (extra) => Text(
//                     extra.name ?? '',
//                     style: Theme.of(context).textTheme.displayMedium?.copyWith(
//                         fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
//                         fontWeight: FontWeight.w400),
//                   ),
//                 ),
//                 if (isNotBlank(orderDetail.notes))
//                   Text(
//                     orderDetail.notes ?? '',
//                     style: Theme.of(context).textTheme.labelLarge?.copyWith(
//                         fontSize: Dimensions.FONT_SIZE_SMALL,
//                         fontWeight: FontWeight.w700),
//                   ),
//               ],
//             ),
//           ],
//         ),
//         const SizedBox(width: 8),
//         Text(
//           '${orderDetail.price} ${tr('rs')}',
//           style: Theme.of(context).textTheme.labelLarge?.copyWith(
//               fontSize: Dimensions.FONT_SIZE_SMALL,
//               fontWeight: FontWeight.w400),
//         ),
//       ],
//     );
//   }
// }
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/models/cart_details_model.dart';
import 'package:quiver/strings.dart';

class OrderMealCard extends StatelessWidget {
  const OrderMealCard(
      {required super.key, required this.orderDetail, this.languageCode});

  final String? languageCode;
  final CartDetails orderDetail;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsetsDirectional.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).shadowColor.withValues(alpha: 0.02),
            offset: const Offset(0, 0),
            blurRadius: 4,
          ),
        ],
      ),
      child: Row(
        children: [
          CachedNetworkImage(
            imageUrl: orderDetail.meal?.imagePath ?? '',
            width: 70.w,
            height: 70.h,
            imageBuilder: (context, imageProvider) => CircleAvatar(
              radius: 35,
              backgroundColor: ColorsManager.scaffoldBackgroundColor,
              backgroundImage: imageProvider,
            ),
            placeholder: (context, url) => AppProgressBar(),
            errorWidget: (context, url, error) => CircleAvatar(
              radius: 35,
              backgroundColor: ColorsManager.grayColor,
              child:
                  const Icon(Icons.error, color: ColorsManager.bodyLargeColor),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: languageCode == null
                ? MealDesc(orderDetail: orderDetail)
                : MealDescScreenshot(orderDetail: orderDetail),
          ),
        ],
      ),
    );
  }
}

class MealDesc extends StatelessWidget {
  const MealDesc({super.key, required this.orderDetail});

  final CartDetails orderDetail;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          (orderDetail.meal?.name ?? ''),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          '${tr('quantity')}: ${orderDetail.quantity ?? 0}',
          style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
              fontWeight: FontWeight.w400),
        ),
        const SizedBox(height: 4),
        ...?orderDetail.extras?.map(
          (extra) => Text(
            extra.name ?? '',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                fontWeight: FontWeight.w400),
          ),
        ),
        if (isNotBlank(orderDetail.notes))
          Text(
            orderDetail.notes ?? '',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_SMALL,
                fontWeight: FontWeight.w700),
          ),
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                orderDetail.meal?.name ?? '',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_SMALL,
                    fontWeight: FontWeight.w400),
                // overflow: TextOverflow.ellipsis,
                softWrap: true,
              ),
              const SizedBox(height: 4),
              Text(
                '${tr('quantity')}: ${orderDetail.quantity ?? 0}',
                style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    fontWeight: FontWeight.w400),
              ),
              const SizedBox(height: 4),
              ...?orderDetail.extras?.map(
                (extra) => Text(
                  extra.name ?? '',
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                      fontWeight: FontWeight.w400),
                ),
              ),
              if (isNotBlank(orderDetail.notes))
                Text(
                  orderDetail.notes ?? '',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w700),
                ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${orderDetail.price} ${tr('rs')}',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_SMALL,
              fontWeight: FontWeight.w400),
        ),
      ],
    );
  }
}
