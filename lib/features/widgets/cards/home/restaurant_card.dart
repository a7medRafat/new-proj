import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/restaurants/restaurant_details_screen.dart';
import 'package:jai/features/widgets/cards/home/status_card.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';

class RestaurantCard extends StatefulWidget {
  const RestaurantCard({super.key});

  @override
  State<RestaurantCard> createState() => _RestaurantCardState();
}

class _RestaurantCardState extends State<RestaurantCard> {
  bool _favourite = false;

  num _distance = 0;

  @override
  void initState() {
    super.initState();
    final branchCubit = BranchCubit.get(context);
    _favourite = branchCubit.branch.favourite ?? false;

    final LocationCubit cubit = LocationCubit.get(context);
    if (cubit.selectedLocation != null &&
        cubit.selectedLocation != null &&
        branchCubit.branch.addressLat != null &&
        branchCubit.branch.addressLong != null) {
      _distance = Utils.calculateDistance(
          myLat: cubit.selectedLocation!.latitude.toString(),
          myLng: cubit.selectedLocation!.longitude.toString(),
          branchLat: branchCubit.branch.addressLat!,
          branchLng: branchCubit.branch.addressLong!);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BranchCubit, BranchesStates>(
      listener: (context, state) {
        if (state is AddFavBranchErrorState) {
          showCustomSnackBar(state.error, context);
          _favourite = !_favourite;
          setState(() {});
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
        final branchCubit = BranchCubit.get(context);
        return InkWell(
          onTap: () {
            if (branchCubit.branch.status == 2) {
              Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => BlocProvider.value(
                          value: branchCubit,
                          child: const RestaurantDetailsScreen())));
            } else {
              showCustomSnackBar(tr('branch_not_available'), context);
            }
          },
          child: Container(
            width: 200.w,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withOpacity(0.05),
                  offset: const Offset(0, 0),
                  blurRadius: 5,
                ),
              ],
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    ClipRRect(
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(10)),
                      child: CachedNetworkImage(
                        imageUrl: branchCubit.branch.logo ?? '',
                        width: 200.w,
                        height: 100.h,
                        fit: BoxFit.cover,
                        progressIndicatorBuilder:
                            (context, url, downloadProgress) =>
                                const CupertinoActivityIndicator(),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (branchCubit.branch.hasSpecialOffer ?? false)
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
                                      fontSize:
                                          Dimensions.FONT_SIZE_EXTRA_SMALL,
                                      fontWeight: FontWeight.w400),
                            ),
                          )
                        else
                          1.pw,
                        IconButton(
                          iconSize: 24,
                          onPressed: () {
                            branchCubit.addFavBranch();
                            // final branchesCubit = BranchesCubit.get(context);
                            _favourite = !_favourite;
                            setState(() {});
                            // branchesCubit.checkFavInSpecialOffers(
                            //     branchCubit.branch.id!, _favourite);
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
                                    key: const ValueKey('icon2'),
                                    fit: BoxFit.cover,
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                8.ph,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              branchCubit.branch.name ?? '',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_SMALL,
                                      fontWeight: FontWeight.w400),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          StatusCard(
                            status: branchCubit.branch.status ?? 1,
                          ),
                        ],
                      ),
                      8.ph,
                      Row(
                        children: [
                          // SvgPicture.asset('clock'.toSvg),
                          // 4.pw,
                          // Text(
                          //   '${branchCubit.branch.processingTime} ${tr('minute')}',
                          //   style: Theme.of(context)
                          //       .textTheme
                          //       .displayMedium
                          //       ?.copyWith(
                          //           fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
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
                                    fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        ],
                      ),
                      6.ph,
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              RatingBar(
                                initialRating:
                                    branchCubit.branch.rates?.toDouble() ?? 0,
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
                                '(${branchCubit.branch.ratesCount ?? 0})',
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
                          Row(
                            children: [
                              SvgPicture.asset('restaurant'.toSvg),
                              6.pw,
                              if (branchCubit.branch.tableBooking ?? false) ...{
                                SvgPicture.asset('booking'.toSvg),
                                6.pw,
                              },
                              if (branchCubit.branch.carDelivering ?? false)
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
        );
      },
    );
  }
}
