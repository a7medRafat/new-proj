import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/wigets/app_progress_bar.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/restaurants/restaurant_details_screen.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/branch_model.dart';

class RestaurantCard extends StatefulWidget {
  const RestaurantCard({super.key, this.fromMap = false, required this.branch});
  final bool fromMap;
  final BranchModel branch;

  @override
  State<RestaurantCard> createState() => _RestaurantCardState();
}

class _RestaurantCardState extends State<RestaurantCard> {
  bool _favourite = false;

  num _distance = 0;

  @override
  void initState() {
    super.initState();

    _favourite = widget.branch.favourite ?? false;
    final LocationCubit cubit = LocationCubit.get(context);
    if (cubit.selectedLocation != null &&
        cubit.selectedLocation != null &&
        widget.branch.addressLat != null &&
        widget.branch.addressLong != null) {
      _distance = Utils.calculateDistance(
          myLat: cubit.selectedLocation!.latitude.toString(),
          myLng: cubit.selectedLocation!.longitude.toString(),
          branchLat: widget.branch.addressLat!,
          branchLng: widget.branch.addressLong!);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BranchCubit, BranchesStates>(
      listener: (context, state) {
        if (state is AddFavBranchErrorState) {
          showCustomSnackBar(state.error, context);

          setState(() {
            _favourite = !_favourite;
          });
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        } else if (state is AddFavBranchSuccessState) {
          final branchCubit = BranchCubit.get(context);
          _favourite = branchCubit.branch.favourite ?? false;
        }
      },
      builder: (context, state) {
        final BranchCubit branchCubit = BranchCubit.get(context);
        return InkWell(
          onTap: () {
            if (widget.branch.status == 2) {
              Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => BlocProvider.value(
                          value: BranchCubit.get(context),
                          child: RestaurantDetailsScreen(
                              isHasTableBooking:
                                  branchCubit.branch.tableBooking ?? false))));
            } else {
              showCustomSnackBar(tr('branch_not_available'), context);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Theme.of(context).cardColor,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      CachedNetworkImage(
                        imageUrl: widget.branch.logo ?? '',
                        width: 80.w,
                        height: 80.h,
                        fit: BoxFit.cover,
                        imageBuilder: (context, imageProvider) => Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        progressIndicatorBuilder:
                            (context, url, downloadProgress) => Center(
                                child: SizedBox(
                                    height: 20.0,
                                    width: 20.0,
                                    child: AppProgressBar())),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                      12.pw,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.branch.name ?? '',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_SMALL,
                                      fontWeight: FontWeight.w400),
                              overflow: TextOverflow.ellipsis,
                            ),
                            8.ph,
                            Row(
                              children: [
                                // SvgPicture.asset('clock'.toSvg),
                                // 4.pw,
                                // Text(
                                //   '${widget.branch.processingTime} ${tr('minute')}',
                                //   style: Theme.of(context)
                                //       .textTheme
                                //       .displayMedium
                                //       ?.copyWith(
                                //           fontSize:
                                //               Dimensions.FONT_SIZE_EXTRA_SMALL,
                                //           fontWeight: FontWeight.w400),
                                // ),
                                // 14.pw,
                                SvgPicture.asset('location'.toSvg),
                                4.pw,
                                Text(
                                  '${_distance.toStringAsFixed(2)} ${tr('km')}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_EXTRA_SMALL,
                                          fontWeight: FontWeight.w400),
                                ),
                              ],
                            ),
                            8.ph,
                            Row(
                              children: [
                                // RatingBar(
                                //   initialRating:
                                //       branchCubit.branch.rates?.toDouble() ?? 0,
                                //   direction: Axis.horizontal,
                                //   allowHalfRating: true,
                                //   itemSize: 10,
                                //   itemCount: 5,
                                //   ratingWidget: RatingWidget(
                                //     full: SvgPicture.asset('star_filled'.toSvg),
                                //     half: SvgPicture.asset('star_half'.toSvg),
                                //     empty: SvgPicture.asset('star'.toSvg),
                                //   ),
                                //   ignoreGestures: true,
                                //   itemPadding:
                                //       const EdgeInsets.symmetric(horizontal: 1),
                                //   onRatingUpdate: (rating) {},
                                // ),
                                // 4.pw,
                                // Text(
                                //   '(${branchCubit.branch.ratesCount ?? 0})',
                                //   style: Theme.of(context)
                                //       .textTheme
                                //       .displayMedium
                                //       ?.copyWith(
                                //           fontSize:
                                //               Dimensions.FONT_SIZE_EXTRA_SMALL,
                                //           fontWeight: FontWeight.w400),
                                // ),
                                // 12.pw,
                                Row(
                                  children: [
                                    SvgPicture.asset('restaurant'.toSvg),
                                    6.pw,
                                    if (widget.branch.tableBooking ??
                                        false) ...{
                                      SvgPicture.asset('booking'.toSvg),
                                      6.pw,
                                    },
                                    if (widget.branch.carDelivering ?? false)
                                      SvgPicture.asset('car'.toSvg),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (widget.branch.hasSpecialOffer ?? false)
                      Container(
                        margin: const EdgeInsets.all(10),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tr('special_offer'),
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                  fontWeight: FontWeight.w400),
                        ),
                      ),
                    if (!widget.fromMap)
                      IconButton(
                        onPressed: () {
                          branchCubit.addFavBranch();

                          _favourite = !_favourite;
                          setState(() {});
                        },
                        icon: CustomAnimatedSwitcher(
                          asset: SvgPicture.asset(
                            _favourite
                                ? 'favourite_filled'.toSvg
                                : 'favourite'.toSvg,
                            height: 16,
                            width: 16,
                            key: ValueKey(_favourite),
                            color: _favourite
                                ? null
                                : Theme.of(context).primaryColor,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
