import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/features/screens/more/my_orders/order_details_screen.dart';
import 'package:jai/features/widgets/cards/base/status_card.dart';
import 'package:jai/models/order_model.dart';

class OrderCard extends StatelessWidget {
  const OrderCard(
      {super.key,
      required this.statusBorderColor,
      required this.statusTextStyle,
      required this.order});

  final TextStyle? statusTextStyle;
  final Color statusBorderColor;
  final OrderModel order;

@override
Widget build(BuildContext context) {
  final cubit = OrderCubit.get(context);
  return InkWell(
    onTap: () => Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (_) => BlocProvider<OrderCubit>.value(
          value: cubit,
          child: const OrderDetailsScreen(),
        ),
      ),
    ),
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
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
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          // صورة الفرع
             Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CachedNetworkImage(
                    imageUrl: order.branch?.logo ?? '',
                    width: 70.w,
                    height: 70.h,
                    fit: BoxFit.cover,
                    imageBuilder: (context, imageProvider) => CircleAvatar(
                      radius: 56,
                      backgroundColor: ColorsManager.scaffoldBackgroundColor,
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
                    progressIndicatorBuilder:
                        (context, url, downloadProgress) =>
                            const CupertinoActivityIndicator(),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${tr('order_number')}: #${order.id}',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_SMALL,
                                  fontWeight: FontWeight.w400),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          order.date ?? '',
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
                ],
              ),
            ),
          const SizedBox(width: 8),
           StatusCard(
                title: order.status ?? '',
                textStyle: statusTextStyle,
                color: statusBorderColor,
              ),
          // Expanded(
          //   child: Column(
          //     crossAxisAlignment: CrossAxisAlignment.start,
          //     children: [
          //       Text(
          //         order.branch?.name ?? '',
          //         style: Theme.of(context).textTheme.labelLarge?.copyWith(
          //               fontSize: 11.sp,
          //               fontWeight: FontWeight.w400,
          //             ),
          //         overflow: TextOverflow.ellipsis,
          //       ),
          //       SizedBox(height: 4.h),
          //       Text(
          //         '${tr('order_number')}: #${order.id}',
          //         style: Theme.of(context).textTheme.displayMedium?.copyWith(
          //               fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
          //               fontWeight: FontWeight.w400,
          //             ),
          //       ),
          //       SizedBox(height: 4.h),
          //       Text(
          //         order.date ?? '',
          //         style: Theme.of(context).textTheme.displayMedium?.copyWith(
          //               fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
          //               fontWeight: FontWeight.w400,
          //             ),
          //       ),
          //     ],
          //   ),
          // ),

          // حالة الطلب
          // Column(
          //   crossAxisAlignment: CrossAxisAlignment.end,
          //   children: [
          //     StatusCard(
          //       title: order.status ?? '',
          //       textStyle: statusTextStyle,
          //       color: statusBorderColor,
          //     ),
          //     if (order.car != null)
          //       Container(
          //         padding: EdgeInsets.all(4.w),
          //         margin: EdgeInsets.only(top: 6.h),
          //         decoration: BoxDecoration(
          //           color: Theme.of(context).colorScheme.secondary,
          //           shape: BoxShape.circle,
          //         ),
          //         child: SvgPicture.asset('car_receiving'.toSvg),
          //       ),
          //   ],
          // ),
        ],
      ),
    ),
  );
}
}


// //
// Container(
//         margin: const EdgeInsets.only(bottom: 8),
//         padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(8),
//           color: Theme.of(context).cardColor,
//           boxShadow: [
//             BoxShadow(
//               color: Theme.of(context).shadowColor.withValues(alpha: 0.02),
//               offset: const Offset(0, 0),
//               blurRadius: 4,
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Expanded(
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   CachedNetworkImage(
//                     imageUrl: reservation.branch?.logo ?? '',
//                     width: 70.w,
//                     height: 70.h,
//                     fit: BoxFit.cover,
//                     imageBuilder: (context, imageProvider) => CircleAvatar(
//                       radius: 56,
//                       backgroundColor: ColorsManager.scaffoldBackgroundColor,
//                       child: Container(
//                         margin: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           image: DecorationImage(
//                             image: imageProvider,
//                             fit: BoxFit.cover,
//                           ),
//                         ),
//                       ),
//                     ),
//                     progressIndicatorBuilder:
//                         (context, url, downloadProgress) =>
//                             const CupertinoActivityIndicator(),
//                     errorWidget: (context, url, error) =>
//                         const Icon(Icons.error),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           '${tr('reservation_number')}: #${reservation.id}',
//                           style: Theme.of(context)
//                               .textTheme
//                               .labelLarge
//                               ?.copyWith(
//                                   fontSize: Dimensions.FONT_SIZE_SMALL,
//                                   fontWeight: FontWeight.w400),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           '${tr('members_count')}: ${reservation.membersCount}',
//                           style: Theme.of(context)
//                               .textTheme
//                               .displayMedium
//                               ?.copyWith(
//                                   fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
//                                   fontWeight: FontWeight.w400),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           reservation.date ?? '',
//                           style: Theme.of(context)
//                               .textTheme
//                               .displayMedium
//                               ?.copyWith(
//                                   fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
//                                   fontWeight: FontWeight.w400),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 8),
//             StatusCard(
//               title: reservation.status ?? '',
//               textStyle: statusTextStyle,
//               color: statusBorderColor,
//             ),
//           ],
//         ),
//       ),