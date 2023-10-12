import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/cards/car/car_detail_widget.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class CarDetailsPopUp extends StatefulWidget {
  const CarDetailsPopUp({super.key});

  @override
  State<CarDetailsPopUp> createState() => _CarDetailsPopUpState();
}

class _CarDetailsPopUpState extends State<CarDetailsPopUp> {
  int _currentIndex = 0;

  final _data = [
    'car'.toImage,
    'car'.toImage,
    'car'.toImage,
    'car'.toImage,
  ];

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      contentPadding: const EdgeInsets.all(20),
      titlePadding: EdgeInsets.only(
          right: context.locale.languageCode == 'ar' ? 20 : 0,
          left: context.locale.languageCode == 'en' ? 20 : 0),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            tr('car_details'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const Close(),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                width: double.maxFinite,
                child: CarouselSlider.builder(
                  options: CarouselOptions(
                    height: 160.h,
                    viewportFraction: 1,
                    enableInfiniteScroll: true,
                    scrollDirection: Axis.horizontal,
                    onPageChanged: (index, _) {
                      _currentIndex = index;
                      setState(() {});
                    },
                  ),
                  itemCount: _data.length,
                  itemBuilder: (BuildContext context, int index, int i) {
                    return ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(_data[index],
                          width: double.infinity, fit: BoxFit.cover),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Center(
                  child: DotsIndicator(
                    dotsCount: _data.length,
                    position: _currentIndex,
                    decorator: DotsDecorator(
                      spacing: const EdgeInsets.symmetric(horizontal: 2),
                      size: const Size(5.0, 5.0),
                      activeSize: const Size(15.0, 5.0),
                      activeColor: Theme.of(context).scaffoldBackgroundColor,
                      color: Theme.of(context)
                          .scaffoldBackgroundColor
                          .withOpacity(0.5),
                      activeShape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5.0)),
                    ),
                  ),
                ),
              ),
            ],
          ),
          14.ph,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              CarDetailWidget(
                title: tr('car_type'),
                data: 'نيسان أكس تريل',
              ),
              CarDetailWidget(
                title: tr('car_plate'),
                data: 'ف ث ر 1345',
              ),
              CarDetailWidget(
                title: tr('car_color'),
                data: 'أبيض',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
