import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/bottom_sheets/rate_restaurant_bottom_sheet.dart';
import 'package:jai/features/widgets/icon_buttons/icon_container.dart';
import 'package:jai/models/branch_model.dart';
import 'package:quiver/strings.dart';

class OrderDetailRestaurantWidget extends StatefulWidget {
  const OrderDetailRestaurantWidget(
      {super.key,
      required this.branch,
      required this.orderStatus,
      this.onShare});

  final BranchModel branch;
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
    _rated = widget.branch.ratedByMe ?? false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            CachedNetworkImage(
              imageUrl: widget.branch.logo ?? '',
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
            // Image.asset('restaurant_circle'.toImage),
            8.pw,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.branch.name ?? '',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                      fontWeight: FontWeight.w400),
                ),
                if (isNotBlank(widget.branch.description)) ...{
                  2.ph,
                  Text(
                    widget.branch.description ?? '',
                    style: Theme.of(context).textTheme.displayMedium?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_SMALL,
                        fontWeight: FontWeight.w400),
                  ),
                },
                if (widget.orderStatus == 4 && !_rated)
                  TextButton(
                    onPressed: () async {
                      _rated = await showModalBottomSheet(
                            context: context,
                            backgroundColor: Colors.transparent,
                            isScrollControlled: true,
                            builder: (builder) => RateRestaurantBottomSheet(
                                branch: widget.branch),
                          ) ??
                          false;
                      setState(() {});
                    },
                    child: Text(
                      tr('rate_store'),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_SMALL,
                          fontWeight: FontWeight.w400),
                    ),
                  ),
              ],
            ),
          ],
        ),
        IconContainer(
          // onTap: () => Share.share('check out my website https://example.com'),
          onTap: widget.onShare,
          iconPath: 'share'.toSvg,
          height: 32,
          width: 32,
        ),
      ],
    );
  }
}
