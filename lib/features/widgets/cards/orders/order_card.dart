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
      required this.statusBackgroundColor,
      this.statusTextStyle,
      required this.order});

  final TextStyle? statusTextStyle;
  final Color statusBackgroundColor;
  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    final cubit = OrderCubit.get(context);
    return InkWell(
      onTap: () => Navigator.push(
          context,
          CupertinoPageRoute(
              builder: (_) => BlocProvider<OrderCubit>.value(
                  value: cubit, child: const OrderDetailsScreen()))),
      child: Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [
          Container(
            margin: EdgeInsetsDirectional.fromSTEB(32, 8, 0, 8),
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withValues(alpha: 0.02),
                  offset: const Offset(0, 0),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 68,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.branch?.name ?? '',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            fontWeight: FontWeight.w400),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${tr('order_number')}: #${order.id}',
                        style: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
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
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    StatusCard(
                      title: order.status ?? '',
                      textStyle: statusTextStyle,
                      color: statusBackgroundColor,
                    ),
                    // if (order.statusId == 1 || order.statusId == 2) ...{
                    //   Row(
                    //     children: [
                    //       SvgPicture.asset('green_dot'.toSvg),
                    //       const SizedBox(width: 4),
                    //       Text(
                    //         order.status ?? '',
                    //         style: Theme.of(context)
                    //             .textTheme
                    //             .labelLarge
                    //             ?.copyWith(
                    //                 fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                    //                 fontWeight: FontWeight.w400),
                    //       ),
                    //     ],
                    //   ),
                    // },
                    // if (order.statusId != 1 && order.statusId != 2)
                    //   StatusCard(
                    //     title: order.status ?? '',
                    //     textStyle: statusTextStyle,
                    //     color: statusBackgroundColor,
                    //   ),
                  ],
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          Stack(
            alignment: context.locale.languageCode == 'ar'
                ? Alignment.topRight
                : Alignment.topLeft,
            children: [
              CachedNetworkImage(
                imageUrl: order.branch?.logo ?? '',
                width: 88.w,
                height: 88.h,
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
                progressIndicatorBuilder: (context, url, downloadProgress) =>
                    const CupertinoActivityIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
              if (order.car != null)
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
