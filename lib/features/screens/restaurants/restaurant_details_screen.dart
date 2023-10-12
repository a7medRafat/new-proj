import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/nav/screens/cart_screen.dart';
import 'package:jai/features/screens/restaurants/details_tabs/menu_view.dart';
import 'package:jai/features/screens/restaurants/details_tabs/table_booking_view.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';
import 'package:jai/features/widgets/custom_packages/animations/tween_animation.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';

class RestaurantDetailsScreen extends StatefulWidget {
  const RestaurantDetailsScreen({super.key, this.hasReservations = true});

  final bool hasReservations;

  @override
  State<RestaurantDetailsScreen> createState() =>
      _RestaurantDetailsScreenState();
}

class _RestaurantDetailsScreenState extends State<RestaurantDetailsScreen> {
  final CarouselController _carouselController = CarouselController();
  bool _favourite = false;
  int _selectedTab = 0;
  int _currentIndex = 0;

  late List<String> tabs;

  final List<String> _data = [
    'restaurant_cover'.toImage,
    'restaurant_cover'.toImage,
    'restaurant_cover'.toImage,
  ];

  @override
  void initState() {
    super.initState();
    tabs = [
      tr('menu'),
      if (widget.hasReservations) tr('table_booking'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: tabs.length,
      child: Scaffold(
        body: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: <Widget>[
                SliverAppBar(
                  pinned: true,
                  snap: false,
                  floating: false,
                  backgroundColor: Theme.of(context).cardColor,
                  expandedHeight: 275.h,
                  leading: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: SvgPicture.asset(
                      'arrow_back'.toSvg,
                      matchTextDirection: true,
                      height: 24,
                      width: 24,
                    ),
                  ),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        CarouselSlider.builder(
                          carouselController: _carouselController,
                          options: CarouselOptions(
                            height: 300.h,
                            viewportFraction: 1,
                            enableInfiniteScroll: true,
                            scrollDirection: Axis.horizontal,
                            onPageChanged: (index, _) {
                              _currentIndex = index;
                              setState(() {});
                            },
                          ),
                          itemCount: _data.length,
                          itemBuilder:
                              (BuildContext context, int index, int i) {
                            return ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(10)),
                              child: Image.asset(
                                _data[index],
                                width: double.infinity,
                                height: 300.h,
                                fit: BoxFit.cover,
                              ),
                            );
                          },
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: DotsIndicator(
                            dotsCount: _data.length,
                            position: _currentIndex,
                            decorator: DotsDecorator(
                              spacing:
                                  const EdgeInsets.symmetric(horizontal: 2),
                              size: const Size(5.0, 5.0),
                              activeSize: const Size(15.0, 5.0),
                              activeColor: Theme.of(context).primaryColor,
                              color: Theme.of(context)
                                  .primaryColor
                                  .withOpacity(0.5),
                              activeShape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5.0)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    // background: Image.asset(
                    //   'restaurant_cover'.toImage,
                    //   width: double.infinity,
                    //   height: 275.h,
                    //   fit: BoxFit.cover,
                    // ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            16.ph,
                            Row(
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
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'لوريم إيبسوم نص شكلي',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(
                                                      fontSize: Dimensions
                                                          .FONT_SIZE_SMALL,
                                                      fontWeight:
                                                          FontWeight.w400),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            4.ph,
                                            Text(
                                              'لوريم إيبسوم طريقة لكتابة النصوص في النشر والتصميم',
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .displayMedium
                                                  ?.copyWith(
                                                      fontSize: Dimensions
                                                          .FONT_SIZE_EXTRA_SMALL,
                                                      fontWeight:
                                                          FontWeight.w400),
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
                                                    full: SvgPicture.asset(
                                                        'star_filled'.toSvg),
                                                    half: SvgPicture.asset(
                                                        'star_half'.toSvg),
                                                    empty: SvgPicture.asset(
                                                        'star'.toSvg),
                                                  ),
                                                  ignoreGestures: true,
                                                  itemPadding: const EdgeInsets
                                                      .symmetric(horizontal: 1),
                                                  onRatingUpdate: (rating) {},
                                                ),
                                                4.pw,
                                                Text(
                                                  '(118)',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .displayMedium
                                                      ?.copyWith(
                                                          fontSize: Dimensions
                                                              .FONT_SIZE_EXTRA_SMALL,
                                                          fontWeight:
                                                              FontWeight.w400),
                                                ),
                                                12.pw,
                                                Row(
                                                  children: [
                                                    SvgPicture.asset(
                                                        'restaurant'.toSvg),
                                                    6.pw,
                                                    if (widget
                                                        .hasReservations) ...{
                                                      SvgPicture.asset(
                                                          'booking'.toSvg),
                                                      6.pw,
                                                    },
                                                    SvgPicture.asset(
                                                        'car'.toSvg),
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
                                            color:
                                                Theme.of(context).primaryColor,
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
                            ),
                            16.ph,
                            if (tabs.length > 1)
                              CustomTabBar(
                                  onTap: (value) {
                                    _selectedTab = value;
                                    setState(() {});
                                  },
                                  takeFullSize: true,
                                  tabs: tabs),
                          ],
                        ),
                      ),
                      _selectedTab == 0
                          ? TweenAnimation(
                              key: UniqueKey(),
                              child: const MenuView(),
                            )
                          : TweenAnimation(
                              key: UniqueKey(),
                              child: const TableBookingView(),
                            ),
                      80.ph,
                    ],
                  ),
                ),
              ],
            ),
            if (_selectedTab == 0)
              InkWell(
                onTap: () => Navigator.push(context,
                    CupertinoPageRoute(builder: (_) => const CartScreen())),
                child: Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Stack(
                    children: [
                      Container(
                        margin: EdgeInsets.only(
                          right: context.locale.languageCode == 'ar' ? 32 : 0,
                          left: context.locale.languageCode == 'en' ? 32 : 0,
                        ),
                        height: 50,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: Theme.of(context).primaryColor,
                          boxShadow: [
                            BoxShadow(
                              color: Theme.of(context)
                                  .shadowColor
                                  .withOpacity(0.02),
                              offset: const Offset(0, 0),
                              blurRadius: 5,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                40.pw,
                                Text(
                                  tr('cart_orders'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w700),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                Text(
                                  '100 ${tr('rs')}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .displaySmall
                                      ?.copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w700),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                12.pw,
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        height: 50,
                        width: 50,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.secondary,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            width: 6,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          '1',
                          style: Theme.of(context)
                              .textTheme
                              .displaySmall
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                  fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
