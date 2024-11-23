import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/favourite_button.dart';
import 'package:jai/core/widgets/restaurant_name.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/models/branch_model.dart';

class RestaurantDetailsCard extends StatefulWidget {
  const RestaurantDetailsCard({super.key, required this.branch});
  final BranchModel branch;

  @override
  State<RestaurantDetailsCard> createState() => _RestaurantDetailsCardState();
}

class _RestaurantDetailsCardState extends State<RestaurantDetailsCard> {
  bool _favourite = false;

  @override
  void initState() {
    super.initState();
    _favourite = widget.branch.favourite ?? false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BranchCubit, BranchesStates>(
      listener: (context, state) {
        if (state is AddFavBranchErrorState) {
          showCustomSnackBar(state.message, context);
          _favourite = !_favourite;
          setState(() {});
          if (state.statusCode == 401) {
            Navigator.pushAndRemoveUntil(
                context,
                CupertinoPageRoute(builder: (_) => const LoginScreen()),
                (route) => false);
          }
        }
      },
      builder: (context, state) {
        final BranchCubit branchCubit = BranchCubit.get(context);
        return Row(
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
                  12.pw,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RestaurantName(
                          branchName: widget.branch.name,
                          maxLine: 2,
                        ),
                        4.ph,
                        widget.branch.description?.isNotEmpty == true
                            ? Text(
                                widget.branch.description ?? '',
                                style: Theme.of(context)
                                    .textTheme
                                    .displayMedium
                                    ?.copyWith(
                                      fontSize:
                                          Dimensions.FONT_SIZE_EXTRA_SMALL,
                                      fontWeight: FontWeight.w400,
                                    ),
                              )
                            : SizedBox.shrink(),
                        4.ph,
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
                                if (widget.branch.carDelivering ?? false)
                                  SvgPicture.asset(
                                    'car'.toSvg,
                                    width: 14,
                                    height: 14,
                                  ),
                                6.pw,
                                if (widget.branch.tableBooking ?? false) ...{
                                  SvgPicture.asset(
                                    'booking'.toSvg,
                                    width: 14,
                                    height: 14,
                                  ),
                                  6.pw,
                                },
                                SvgPicture.asset(
                                  'restaurant'.toSvg,
                                  width: 14,
                                  height: 14,
                                ),
                                6.pw,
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
            FavoriteButton(
              isFavourite: _favourite,
              onPressed: () {
                branchCubit.addFavBranch(
                    widget.branch.id!, widget.branch.favourite ?? false);
                setState(() {
                  _favourite = !_favourite;
                });
              },
              unSelectedColor: ColorsManager.primaryColor,
            ),
          ],
        );
      },
    );
  }
}
