import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branches_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/restaurants/restaurant_details_screen.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/branch_model.dart';

class RestaurantCard extends StatefulWidget {
  const RestaurantCard({super.key, required this.branch, this.fromMap = false});
  final BranchModel branch;
  final bool fromMap;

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
    return BlocConsumer<BranchesCubit, BranchesStates>(
      listener: (context, state) {
        if (state is AddFavBranchErrorState) {
          showCustomSnackBar(state.error, context);
          _favourite = !_favourite;
          setState(() {});
        }
      },
      builder: (context, state) {
        final BranchesCubit cubit = BranchesCubit.get(context);
        return InkWell(
          onTap: () => Navigator.push(
              context,
              CupertinoPageRoute(
                  builder: (_) =>
                      RestaurantDetailsScreen(branch: widget.branch))),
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
                            (context, url, downloadProgress) =>
                                const CupertinoActivityIndicator(),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                      // Image.asset(
                      //   'restaurant_circle'.toImage,
                      //   fit: BoxFit.cover,
                      // ),
                      12.pw,
                      Column(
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
                              RatingBar(
                                initialRating:
                                    widget.branch.rates?.toDouble() ?? 0,
                                direction: Axis.horizontal,
                                allowHalfRating: true,
                                itemSize: 10,
                                itemCount: 5,
                                ratingWidget: RatingWidget(
                                  full: SvgPicture.asset('star_filled'.toSvg),
                                  half: SvgPicture.asset('star_half'.toSvg),
                                  empty: SvgPicture.asset('star'.toSvg),
                                ),
                                ignoreGestures: true,
                                itemPadding:
                                    const EdgeInsets.symmetric(horizontal: 1),
                                onRatingUpdate: (rating) {},
                              ),
                              4.pw,
                              Text(
                                '(${widget.branch.ratesCount ?? 0})',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(
                                        fontSize:
                                            Dimensions.FONT_SIZE_EXTRA_SMALL,
                                        fontWeight: FontWeight.w400),
                              ),
                              12.pw,
                              Row(
                                children: [
                                  SvgPicture.asset('restaurant'.toSvg),
                                  6.pw,
                                  if (widget.branch.tableBooking ?? false) ...{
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
                    ],
                  ),
                ),
                Column(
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
                          cubit.addFavBranch(widget.branch.id);

                          _favourite = !_favourite;
                          setState(() {});
                        },
                        icon: CustomAnimatedSwitcher(
                          asset: _favourite
                              ? SvgPicture.asset(
                                  'favourite_filled'.toSvg,
                                  height: 16,
                                  width: 16,
                                  key: const ValueKey('icon1'),
                                  fit: BoxFit.cover,
                                )
                              : SvgPicture.asset(
                                  'favourite'.toSvg,
                                  height: 16,
                                  width: 16,
                                  color: Theme.of(context).primaryColor,
                                  key: const ValueKey('icon2'),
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
