import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/features/screens/restaurants/restaurant_details_screen.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/order_model.dart';

class ReorderCard extends StatelessWidget {
  const ReorderCard({super.key, required this.order});

  final OrderModel order;

  @override
  Widget build(BuildContext context) {
    // final MFCardPaymentView mfCardView =
    //     MFCardPaymentView(cardViewStyle: CardView.cardViewStyle());

    return InkWell(
      onTap: () {
// Navigator.push(
//           context,
//           CupertinoPageRoute(
//               builder: (_) => PaymentScreen(
//                     reorder: true,
//                     supplierDetails: order.branch?.supplierDetails,
//                     id: order.id,
//                     total: order.amount,
//                     mfCardView: mfCardView,
//                   ))

        if (order.branch?.receiving == true) {
          Navigator.push(
              context,
              CupertinoPageRoute(
                  builder: (_) => BlocProvider.value(
                      value: BranchCubit.get(context),
                      child: RestaurantDetailsScreen(
                        branch: order.branch!,
                      ))));
        } else {
          showCustomSnackBar(tr('branch_not_available'), context);
        }
      },
      child: SizedBox(
        width: 240.w,
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            Container(
              margin: EdgeInsetsDirectional.fromSTEB(32, 0, 0, 0),
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Theme.of(context).cardColor,
                boxShadow: [
                  BoxShadow(
                    color:
                        Theme.of(context).shadowColor.withValues(alpha: 0.02),
                    offset: const Offset(0, 0),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 45,
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          order.branch?.name ?? '',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_SMALL,
                                  fontWeight: FontWeight.w400),
                          overflow: TextOverflow.ellipsis,
                        ),

                        // const SizedBox(height: 8),
                        // Row(
                        //   children: [
                        //     Text(
                        //       '${order.amount ?? 0} ${tr('rs')}',
                        //       style: Theme.of(context)
                        //           .textTheme
                        //           .labelLarge
                        //           ?.copyWith(
                        //               fontSize: Dimensions.FONT_SIZE_SMALL,
                        //               fontWeight: FontWeight.w700),
                        //     ),
                        //     const SizedBox(width: 16),
                        //     SvgPicture.asset('clock'.toSvg),
                        //     const SizedBox(width: 4),
                        //     Text(
                        //       '${order.processingTime ?? 0} ${tr('minute')}',
                        //       style: Theme.of(context)
                        //           .textTheme
                        //           .displayMedium
                        //           ?.copyWith(
                        //               fontSize:
                        //                   Dimensions.FONT_SIZE_EXTRA_SMALL,
                        //               fontWeight: FontWeight.w400),
                        //     ),
                      ],
                    ),
                  ),
                  // const SizedBox(width: 8),
                  // IconContainer(
                  //   onTap: () {},
                  //   height: 22,
                  //   width: 22,
                  //   iconPath: 'plus'.toSvg,
                  //   color: Theme.of(context).colorScheme.secondary,
                  // ),
                  const SizedBox(width: 8),
                ],
              ),
            ),
            CachedNetworkImage(
              imageUrl: order.branch?.logo ?? '',
              width: 68.w,
              height: 68.h,
              fit: BoxFit.cover,
              imageBuilder: (context, imageProvider) => CircleAvatar(
                radius: 42,
                backgroundColor: ColorsManager.scaffoldBackgroundColor,
                child: Container(
                  margin: const EdgeInsets.all(6),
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
      ),
    );
  }
}
