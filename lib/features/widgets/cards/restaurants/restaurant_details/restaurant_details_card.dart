import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/widgets/restaurant_name.dart';
import 'package:jai/core/widgets/restaurants_icons.dart';
import 'package:jai/cubit/branches/branch_cubit.dart';
import 'package:jai/cubit/branches/branches_states.dart';
import 'package:jai/models/branch_model.dart';

class RestaurantDetailsCard extends StatefulWidget {
  const RestaurantDetailsCard({super.key, required this.branch});
  final BranchModel branch;

  @override
  State<RestaurantDetailsCard> createState() => _RestaurantDetailsCardState();
}

class _RestaurantDetailsCardState extends State<RestaurantDetailsCard> {
  @override
  void initState() {
    super.initState();

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BranchCubit, BranchesStates>(
      builder: (context, state) {
        return Row(
          spacing: 8,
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
              progressIndicatorBuilder: (context, url, downloadProgress) =>
                  const CupertinoActivityIndicator(),
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 8,
                children: [
                  RestaurantName(
                    branchName: widget.branch.name,
                    maxLine: 2,
                  ),
                  if (widget.branch.description?.isNotEmpty == true) ...{
                    Text(
                      widget.branch.description ?? '',
                      style:
                          Theme.of(context).textTheme.displayMedium?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                fontWeight: FontWeight.w400,
                              ),
                    )
                  },
                  RestaurantsIcons(
                      carDelivering: widget.branch.carDelivering,
                      tableBooking: widget.branch.tableBooking),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
