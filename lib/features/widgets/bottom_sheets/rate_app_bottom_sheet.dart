import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';

class RateAppBottomSheet extends StatefulWidget {
  const RateAppBottomSheet({Key? key}) : super(key: key);

  @override
  State<RateAppBottomSheet> createState() => _RateAppBottomSheetState();
}

class _RateAppBottomSheetState extends State<RateAppBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(16),
        ),
        color: Theme.of(context).cardColor,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: SvgPicture.asset(
                  'close'.toSvg,
                  matchTextDirection: true,
                ),
              ),
            ],
          ),
          4.ph,
          RatingBar(
            initialRating: 4,
            direction: Axis.horizontal,
            allowHalfRating: true,
            itemSize: 26,
            itemCount: 5,
            ratingWidget: RatingWidget(
              full: SvgPicture.asset(
                'star_filled'.toSvg,
                color: Theme.of(context).colorScheme.secondary,
              ),
              half: SvgPicture.asset(
                'star_half'.toSvg,
                color: Theme.of(context).colorScheme.secondary,
              ),
              empty: SvgPicture.asset(
                'star'.toSvg,
                color: Theme.of(context).colorScheme.secondary,
              ),
            ),
            ignoreGestures: true,
            itemPadding: const EdgeInsets.symmetric(horizontal: 4),
            onRatingUpdate: (rating) {},
          ),
          18.ph,
          Text(
            tr('rate_app'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                fontWeight: FontWeight.w700),
          ),
          8.ph,
          Text(
            tr('store_rating'),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: Dimensions.FONT_SIZE_LARGE,
                fontWeight: FontWeight.w400),
          ),
          48.ph,
          Row(
            children: [
              20.pw,
              Expanded(
                child: CustomButton(
                  onTap: () {},
                  title: tr('go_to_store'),
                ),
              ),
              12.pw,
              Expanded(
                child: CustomButton(
                  onTap: () => Navigator.pop(context),
                  title: tr('not_now'),
                  color: Theme.of(context).scaffoldBackgroundColor,
                  textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      fontWeight: FontWeight.w700),
                ),
              ),
              20.pw,
            ],
          ),
          38.ph,
        ],
      ),
    );
  }
}
