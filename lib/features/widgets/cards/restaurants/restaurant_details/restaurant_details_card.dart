import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';

class RestaurantDetailsCard extends StatefulWidget {
  const RestaurantDetailsCard({super.key, this.hasReservations = false});

  final bool hasReservations;

  @override
  State<RestaurantDetailsCard> createState() => _RestaurantDetailsCardState();
}

class _RestaurantDetailsCardState extends State<RestaurantDetailsCard> {
  bool _favourite = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Image.asset(
                'restaurant_circle'.toImage,
                fit: BoxFit.cover,
              ),
              12.pw,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'لوريم إيبسوم نص شكلي',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_SMALL,
                          fontWeight: FontWeight.w400),
                      overflow: TextOverflow.ellipsis,
                    ),
                    4.ph,
                    Text(
                      'لوريم إيبسوم طريقة لكتابة النصوص في النشر والتصميم',
                      style: Theme.of(context)
                          .textTheme
                          .displayMedium
                          ?.copyWith(
                              fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                              fontWeight: FontWeight.w400),
                    ),
                    4.ph,
                    Row(
                      children: [
                        RatingBar(
                          initialRating: 4,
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
                          '(118)',
                          style: Theme.of(context)
                              .textTheme
                              .displayMedium
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_EXTRA_SMALL,
                                  fontWeight: FontWeight.w400),
                        ),
                        12.pw,
                        Row(
                          children: [
                            SvgPicture.asset('restaurant'.toSvg),
                            6.pw,
                            if (widget.hasReservations) ...{
                              SvgPicture.asset('booking'.toSvg),
                              6.pw,
                            },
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
        IconButton(
          onPressed: () {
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
        // IconButton(
        //   onPressed: () =>
        //       setState(() => _favourite = !_favourite),
        //   icon: CustomAnimatedSwitcher(
        //     asset: _favourite
        //         ? SvgPicture.asset(
        //             'heart_filled'.toSvg,
        //             key: const ValueKey('icon1'),
        //           )
        //         : SvgPicture.asset(
        //             'heart'.toSvg,
        //             key: const ValueKey('icon2'),
        //           ),
        //   ),
        // ),
      ],
    );
  }
}
