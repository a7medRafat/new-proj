import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/favorite_button.dart';
import 'package:jai/core/widgets/restaurant_name.dart';
import 'package:jai/core/widgets/special_label.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/restaurants/restaurant_details_screen.dart';
import 'package:jai/features/widgets/cards/home/status_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/branch_model.dart';

class RestaurantHomeCard extends StatefulWidget {
  const RestaurantHomeCard({required super.key, required this.branch});
  final BranchModel branch;
  @override
  State<RestaurantHomeCard> createState() => _RestaurantHomeCardState();
}

class _RestaurantHomeCardState extends State<RestaurantHomeCard> {
  bool _isFavorite = false;

  num _distance = 0;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.branch.favorite ?? false;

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
          showCustomSnackBar(state.message, context);
          setState(() {
            _isFavorite = !state.oldFav;
          });
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        } else if (state is AddFavBranchSuccessState) {
          setState(() {
            _isFavorite = state.isFav;
          });
        }
      },
      builder: (context, state) {
        final branchCubit = BranchCubit.get(context);
        return InkWell(
          onTap: () {
            if (widget.branch.receiving == true) {
              Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => BlocProvider.value(
                          value: branchCubit,
                          child: RestaurantDetailsScreen(
                            branchId: widget.branch.id!,
                          ))));
            } else {
              showCustomSnackBar(tr('branch_not_available'), context,
                  isToast: true);
            }
          },
          child: Container(
            width: 200.w,
            height: 180.h,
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
                        imageUrl: widget.branch.logo ?? '',
                        width: 200.w,
                        height: 100.h,
                        fit: BoxFit.cover,
                        progressIndicatorBuilder:
                            (context, url, downloadProgress) => Center(
                                child: SizedBox(
                                    height: 20.0,
                                    width: 20.0,
                                    child: const AppProgressBar())),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                      ),
                    ),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //   children: [

                    //   ],
                    // ),

                    PositionedDirectional(
                      end: 4,
                      child: Container(
                        width: 30,
                        height: 30,
                        margin: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          shape: BoxShape.circle,
                        ),
                        child: FavoriteButton(
                          key: ValueKey(widget.branch.id),
                          isFavorite: _isFavorite,
                          onPressed: () {
                            branchCubit.addFavBranch(
                                widget.branch.id!, _isFavorite);
                          },
                          unSelectedColor: ColorsManager.grayColor,
                        ),
                      ),
                    ),

                    widget.branch.receiving == false
                        ? ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(10)),
                            child: Container(
                              color: Colors.black.withOpacity(0.4),
                              width: 200.w,
                              height: 100.h,
                              child: Center(
                                child: StatusCard(
                                  isReceiving: widget.branch.receiving ?? true,
                                ),
                              ),
                            ))
                        : PositionedDirectional(
                            start: 0,
                            child: widget.branch.hasSpecialOffer ?? false
                                ? SpecialLabel()
                                : const SizedBox.shrink()),
                  ],
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  child: SizedBox(
                    height: 80,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RestaurantName(
                          branchName: widget.branch.name,
                          maxLine: 2,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                SvgPicture.asset(
                                  'location'.toSvg,
                                  height: 16,
                                  width: 16,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${_distance.toStringAsFixed(2)} ${tr('km')}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displayMedium
                                      ?.copyWith(
                                          fontSize: Dimensions.FONT_SIZE_SMALL,
                                          fontWeight: FontWeight.w400),
                                ),
                              ],
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (widget.branch.carDelivering ?? false) ...{
                                  SvgPicture.asset(
                                    'car'.toSvg,
                                    width: 14,
                                    height: 14,
                                  ),
                                  const SizedBox(width: 6),
                                },
                                if (widget.branch.tableBooking ?? false) ...{
                                  SvgPicture.asset(
                                    'booking'.toSvg,
                                    width: 14,
                                    height: 14,
                                  ),
                                  const SizedBox(width: 6),
                                },
                                SvgPicture.asset(
                                  'restaurant'.toSvg,
                                  width: 14,
                                  height: 14,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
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
