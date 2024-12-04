import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:dots_indicator/dots_indicator.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/models/image_model.dart';

class RestaurantImagesCarouselSlidersWidget extends StatefulWidget {
  const RestaurantImagesCarouselSlidersWidget(
      {super.key, required this.images});

  final List<ImageModel> images;

  @override
  State<RestaurantImagesCarouselSlidersWidget> createState() =>
      _RestaurantImagesCarouselSlidersWidgetState();
}

class _RestaurantImagesCarouselSlidersWidgetState
    extends State<RestaurantImagesCarouselSlidersWidget> {
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        CarouselSlider.builder(
          carouselController: _carouselController,
          options: CarouselOptions(
            height: double.maxFinite,
            viewportFraction: 1,
            enableInfiniteScroll: true,
            scrollDirection: Axis.horizontal,
            onPageChanged: (index, _) {
              _currentIndex = index;
              setState(() {});
            },
          ),
          itemCount: widget.images.length,
          itemBuilder: (BuildContext context, int index, int i) =>
              RepaintBoundary(
            child: CachedNetworkImage(
              imageUrl: (widget.images.isNotEmpty &&
                      widget.images[index].imagePath != null &&
                      widget.images[index].imagePath!.isNotEmpty)
                  ? widget.images[index].imagePath!
                  : '',
              width: double.maxFinite,
              height: double.maxFinite,
              fit: BoxFit.cover,
              imageBuilder: (context, imageProvider) => Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: imageProvider,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              progressIndicatorBuilder: (context, url, downloadProgress) {
                return Center(
                  child: SizedBox(
                    height: 40.0,
                    width: 40.0,
                    child: const AppProgressBar(),
                  ),
                );
              },
              errorWidget: (context, url, error) => const Icon(Icons.error),
            ),
          ),
        ),
        if (widget.images.isNotEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: DotsIndicator(
              dotsCount: widget.images.length,
              position: _currentIndex,
              decorator: DotsDecorator(
                spacing: const EdgeInsets.symmetric(horizontal: 2),
                size: const Size(5.0, 5.0),
                activeSize: const Size(15.0, 5.0),
                activeColor: Colors.white,
                color: Colors.white,
                activeShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5.0)),
              ),
            ),
          ),
      ],
    );
  }
}
