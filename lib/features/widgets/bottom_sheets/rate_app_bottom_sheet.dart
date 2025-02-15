import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:url_launcher/url_launcher.dart';

class RateAppBottomSheet extends StatefulWidget {
  const RateAppBottomSheet({super.key, this.description});

  final String? description;

  @override
  State<RateAppBottomSheet> createState() => _RateAppBottomSheetState();
}

class _RateAppBottomSheetState extends State<RateAppBottomSheet> {
  _openAppStore() async {
    final String appId = 'com.kabret.jai';
    final String androidUrl =
        'https://play.google.com/store/apps/details?id=$appId';
    final String iosUrl = 'https://apps.apple.com/app/id6469503666';
    final String storeUrl = Platform.isAndroid ? androidUrl : iosUrl;

    if (await canLaunchUrl(Uri.parse(storeUrl))) {
      await launchUrl(Uri.parse(storeUrl),
          mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $storeUrl';
    }
  }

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
          const Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Close(),
            ],
          ),
          const SizedBox(height: 4),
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
          const SizedBox(height: 18),
          Text(
            tr('rate_app'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_EXTRA_LARGE,
                fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              widget.description ?? tr('store_rating') + tr('store_rating'),
              softWrap: true,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_LARGE,
                  fontWeight: FontWeight.w400),
            ),
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              const SizedBox(width: 20),
              Expanded(
                child: CustomButton(
                  onTap: () {
                    _openAppStore();
                  },
                  title: tr('go_to_store'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  onTap: () => Navigator.of(context).pop(),
                  title: tr('not_now'),
                  color: ColorsManager.scaffoldBackgroundColor,
                  textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_LARGE,
                      fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 20),
            ],
          ),
          const SizedBox(height: 38),
        ],
      ),
    );
  }
}
