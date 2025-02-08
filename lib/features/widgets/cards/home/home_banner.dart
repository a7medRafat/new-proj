import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';

class HomeBanner extends StatelessWidget {
  final String? imgUrl;
  final int index;
  const HomeBanner({super.key, required this.imgUrl, required this.index});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20.0)),
      child: CachedNetworkImage(
        imageUrl: imgUrl ?? '',
        width: double.maxFinite,
        cacheKey: 'slider_$index',
        fit: BoxFit.cover,
        placeholder: (context, url) => AppProgressBar(),
        errorWidget: (context, url, error) => const Icon(Icons.error),
      ),
    );
  }
}
