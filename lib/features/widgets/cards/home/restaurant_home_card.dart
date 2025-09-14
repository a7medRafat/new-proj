import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dialog_utils.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/core/widgets/favorite_button.dart';
import 'package:jai/core/widgets/location_label.dart';
import 'package:jai/core/widgets/restaurant_name.dart';
import 'package:jai/core/widgets/restaurants_icons.dart';
import 'package:jai/core/widgets/special_label.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/restaurants/restaurant_details_screen.dart';
import 'package:jai/features/widgets/cards/home/closed_label.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/branch_model.dart';

class RestaurantHomeCard extends StatefulWidget {
  const RestaurantHomeCard({
    required super.key,
    required this.branch,
    this.isGuest = false,
  });
  final BranchModel branch;
  final bool isGuest;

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
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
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
            if (widget.isGuest) {
              showLoginRequiredDialog(context);
              return;
            }

            if (widget.branch.receiving == true) {
              Navigator.push(
                context,
                CupertinoPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: branchCubit,
                    child: RestaurantDetailsScreen(
                      branch: widget.branch,
                    ),
                  ),
                ),
              );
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
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).cardColor,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).shadowColor.withValues(alpha: 0.05),
                  offset: const Offset(0, 0),
                  blurRadius: 5,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        decoration: const BoxDecoration(
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(8),
                                topRight: Radius.circular(8))),
                        child: CachedNetworkImage(
                          imageUrl:
                              widget.branch.coverImages?.first.imagePath ?? '',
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
                      PositionedDirectional(
                        start: 4,
                        bottom: 4.0,
                        child: Container(
                          width: 40, // Explicit width
                          height: 40, // Explicit height
                          margin: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            shape: BoxShape.rectangle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2.0,
                            ),
                            borderRadius: BorderRadius.all(
                                Radius.circular(8.0)), // Rounded corners
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(
                                8.0), // Match the Container's borderRadius
                            child: CachedNetworkImage(
                              imageUrl: widget.branch.logo ?? '',
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              progressIndicatorBuilder:
                                  (context, url, downloadProgress) => Center(
                                child: SizedBox(
                                  height: 20.0,
                                  width: 20.0,
                                  child: const AppProgressBar(),
                                ),
                              ),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.error),
                            ),
                          ),
                        ),
                      ),
                      PositionedDirectional(
                        end: 4.0,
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
                              if (widget.isGuest) {
                                showLoginRequiredDialog(context);
                                return;
                              }
                              branchCubit.addFavBranch(
                                  widget.branch.id!, _isFavorite);
                            },
                            unSelectedColor: ColorsManager.grayColor,
                          ),
                        ),
                      ),
                      widget.branch.receiving == false
                          ? Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.4),
                                borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(8)),
                              ),
                              width: 200.w,
                              height: 100.h,
                              child: Center(
                                child: const ClosedLabel(),
                              ),
                            )
                          : PositionedDirectional(
                              start: 0,
                              child: widget.branch.hasSpecialOffer ?? false
                                  ? const SpecialLabel()
                                  : const SizedBox.shrink()),
                    ],
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RestaurantName(
                          branchName: widget.branch.name,
                          maxLine: 2,
                        ),

                        const SizedBox(height: 18),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            LocationLabel(distance: _distance),
                            RestaurantsIcons(
                              carDelivering: widget.branch.carDelivering,
                              tableBooking: widget.branch.tableBooking,
                            ),
                          ]
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
