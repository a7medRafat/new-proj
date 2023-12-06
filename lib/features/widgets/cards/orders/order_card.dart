import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/orders/order_cubit.dart';
import 'package:jai/features/screens/more/my_orders/order_details_screen.dart';
import 'package:jai/features/widgets/cards/base/status_card.dart';

class OrderCard extends StatelessWidget {
  const OrderCard(
      {super.key,
      // this.onTap,
      // required this.status,
      required this.statusBackgroundColor,
      // this.isHistory = false,
      // this.isCarReceiving = false,
      this.statusTextStyle});

  // final VoidCallback? onTap;
  // final String status;
  final TextStyle? statusTextStyle;
  final Color statusBackgroundColor;
  // final bool isHistory;
  // final bool isCarReceiving;

  @override
  Widget build(BuildContext context) {
    final cubit = OrderCubit.get(context);
    final order = cubit.order;
    return InkWell(
      onTap: () => Navigator.push(
          context,
          CupertinoPageRoute(
              builder: (_) => BlocProvider<OrderCubit>.value(
                  value: cubit, child: const OrderDetailsScreen()))),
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
                        order.branch?.name ?? '',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_SMALL,
                            fontWeight: FontWeight.w400),
                        overflow: TextOverflow.ellipsis,
                      ),
                      4.ph,
                      Text(
                        '${tr('order_number')}: #${order.id}',
                        style: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                fontWeight: FontWeight.w400),
                      ),
                      4.ph,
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
                8.pw,
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (order.statusId == 1 || order.statusId == 2) ...{
                      Row(
                        children: [
                          SvgPicture.asset('green_dot'.toSvg),
                          4.pw,
                          Text(
                            order.status ?? '',
                            style: Theme.of(context)
                                .textTheme
                                .labelLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                    },
                    if (order.statusId != 1 && order.statusId != 2)
                      StatusCard(
                        title: order.status ?? '',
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
              CachedNetworkImage(
                imageUrl: order.branch?.logo ?? '',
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
