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
import 'package:jai/core/widgets/location_label.dart';
import 'package:jai/core/widgets/restaurant_name.dart';
import 'package:jai/core/widgets/restaurants_icons.dart';
import 'package:jai/core/widgets/special_label.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/cubit/location/location_cubit.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/restaurants/restaurant_details_screen.dart';
import 'package:jai/features/widgets/cards/home/status_card.dart';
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
  bool _isFavorite = false;
  late final BranchModel branch;
  num _distance = 0;

  @override
  void initState() {
    super.initState();
    branch = widget.branch;
    _isFavorite = branch.favorite ?? false;
    final LocationCubit cubit = LocationCubit.get(context);
    if (cubit.selectedLocation != null &&
        cubit.selectedLocation != null &&
        branch.addressLat != null &&
        branch.addressLong != null) {
      _distance = Utils.calculateDistance(
          myLat: cubit.selectedLocation!.latitude.toString(),
          myLng: cubit.selectedLocation!.longitude.toString(),
          branchLat: branch.addressLat!,
          branchLng: branch.addressLong!);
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
            _isFavorite = state.oldFav;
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
        return InkWell(
          onTap: () {
            if (widget.branch.receiving == true) {
              Navigator.push(
                  context,
                  CupertinoPageRoute(
                      builder: (_) => BlocProvider.value(
                          value: BranchCubit.get(context),
                          child: RestaurantDetailsScreen(
                            branchId: widget.branch.id!,
                          ))));
            } else {
              showCustomSnackBar(tr('branch_not_available'), context);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(8),
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: Theme.of(context).cardColor,
            ),
            child: Row(
              spacing: 10,
              children: [
                Stack(children: [
                  CachedNetworkImage(
                    imageUrl: branch.logo ?? '',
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
                                child: const AppProgressBar())),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                  ),
                  widget.branch.receiving == false
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(50),
                          child: Container(
                            color: Colors.black.withValues(alpha: 0.4),
                            width: 80.w,
                            height: 80.h,
                            child: Center(
                              child: StatusCard(
                                isReceiving: widget.branch.receiving ?? true,
                              ),
                            ),
                          ))
                      : PositionedDirectional(
                          bottom: 0,
                          child: widget.branch.hasSpecialOffer ?? false
                              ? SpecialLabel()
                              : const SizedBox.shrink()),
                ]),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        spacing: 8,
                        children: [
                          Flexible(
                            child: RestaurantName(
                              branchName: widget.branch.name,
                              maxLine: 1,
                            ),
                          ),
                          if (!widget.fromMap)
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: ColorsManager.lightGrayColor,
                                shape: BoxShape.circle,
                              ),
                              child: FavoriteButton(
                                key: ValueKey(widget.branch.id),
                                isFavorite: _isFavorite,
                                onPressed: () {
                                  BranchCubit.get(context).addFavBranch(
                                      widget.branch.id!, _isFavorite);
                                },
                                unSelectedColor: ColorsManager.primaryColor,
                              ),
                            ),
                        ],
                      ),
                      LocationLabel(distance: _distance),
                      RestaurantsIcons(
                          carDelivering: branch.carDelivering,
                          tableBooking: branch.tableBooking),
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
