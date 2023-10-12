import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class RestaurantImagesCarouselSlidersWidget extends StatefulWidget {
  const RestaurantImagesCarouselSlidersWidget({super.key, required this.data});

  final List<String> data;

  @override
  State<RestaurantImagesCarouselSlidersWidget> createState() =>
      _RestaurantImagesCarouselSlidersWidgetState();
}

class _RestaurantImagesCarouselSlidersWidgetState
    extends State<RestaurantImagesCarouselSlidersWidget> {
  final CarouselController _carouselController = CarouselController();

  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        CarouselSlider.builder(
          carouselController: _carouselController,
          options: CarouselOptions(
            height: 300.h,
            viewportFraction: 1,
            aspectRatio: 1,
            enableInfiniteScroll: true,
            scrollDirection: Axis.horizontal,
            onPageChanged: (index, _) {
              _currentIndex = index;
              setState(() {});
            },
          ),
          itemCount: widget.data.length,
          itemBuilder: (BuildContext context, int index, int i) {
            return ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(10)),
              child: Image.asset(
                widget.data[index],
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
            dotsCount: widget.data.length,
            position: _currentIndex,
            decorator: DotsDecorator(
              spacing: const EdgeInsets.symmetric(horizontal: 2),
              size: const Size(5.0, 5.0),
              activeSize: const Size(15.0, 5.0),
              activeColor: Theme.of(context).primaryColor,
              color: Theme.of(context).primaryColor.withOpacity(0.5),
              activeShape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5.0)),
            ),
          ),
        ),
      ],
    );
  }
}
