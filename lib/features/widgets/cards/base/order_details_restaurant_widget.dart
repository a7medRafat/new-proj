import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/features/widgets/bottom_sheets/rate_restaurant_bottom_sheet.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';
import 'package:quiver/strings.dart';

class OrderDetailRestaurantWidget extends StatefulWidget {
  const OrderDetailRestaurantWidget(
      {super.key,
      required this.orderStatus,
      this.onShare,
      this.isReservation = false});

  final bool isReservation;
  final int orderStatus;
  final VoidCallback? onShare;

  @override
  State<OrderDetailRestaurantWidget> createState() =>
      _OrderDetailRestaurantWidgetState();
}

class _OrderDetailRestaurantWidgetState
    extends State<OrderDetailRestaurantWidget> {
  bool _rated = true;

  @override
  void initState() {
    super.initState();
    final BranchCubit branchCubit = BranchCubit.get(context);

    _rated = branchCubit.branch.ratedByMe ?? false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final BranchCubit branchCubit = BranchCubit.get(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              CachedNetworkImage(
                imageUrl: branchCubit.branch.logo ?? '',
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
              8.pw,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      branchCubit.branch.name ?? '',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_DEFAULT,
                          fontWeight: FontWeight.w400),
                    ),
                    if (isNotBlank(branchCubit.branch.description)) ...{
                      2.ph,
                      Text(
                        branchCubit.branch.description ?? '',
                        style: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_SMALL,
                                fontWeight: FontWeight.w400),
                      ),
                    },
                    // if (((widget.isReservation && widget.orderStatus == 2) ||
                    //         (!widget.isReservation &&
                    //             widget.orderStatus == 4)) &&
                    //     !_rated)
                    //   TextButton(
                    //     onPressed: () async {
                    //       _rated = await showModalBottomSheet(
                    //             context: context,
                    //             backgroundColor: Colors.transparent,
                    //             isScrollControlled: true,
                    //             builder: (builder) =>
                    //                 BlocProvider<BranchCubit>.value(
                    //                     value: branchCubit,
                    //                     child:
                    //                         const RateRestaurantBottomSheet()),
                    //           ) ??
                    //           false;
                    //       setState(() {});
                    //     },
                    //     child: Text(
                    //       tr('rate_store'),
                    //       style: Theme.of(context)
                    //           .textTheme
                    //           .bodySmall
                    //           ?.copyWith(
                    //               fontSize: Dimensions.FONT_SIZE_SMALL,
                    //               fontWeight: FontWeight.w400),
                    //     ),
                    //   ),
                  ],
                ),
              ),
            ],
          ),
        ),
        IconContainer(
          onTap: widget.onShare,
          iconPath: 'share'.toSvg,
          height: 32,
          width: 32,
        ),
      ],
    );
  }
}
