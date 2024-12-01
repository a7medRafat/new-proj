import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/custom_packages/animations/custom_animated_switcher.dart';

class LocationCard extends StatefulWidget {
  const LocationCard(
      {super.key,
      required this.assetPath,
      required this.title,
      this.isLast = false,
      this.canFav = false,
      this.onTap,
      this.onDeleteLocation});

  final String assetPath;
  final String title;
  final bool canFav;
  final bool isLast;
  final VoidCallback? onTap;
  final VoidCallback? onDeleteLocation;

  @override
  State<LocationCard> createState() => _LocationCardState();
}

class _LocationCardState extends State<LocationCard> {
  bool _fav = true;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: widget.onTap,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  SvgPicture.asset(widget.assetPath),
                  const SizedBox(width: 10),
                  Text(
                    widget.title,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
              if (widget.canFav)
                InkWell(
                  onTap: () {
                    _fav = !_fav;
                    widget.onDeleteLocation!();
                    setState(() {});
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: CustomAnimatedSwitcher(
                      asset: _fav
                          ? SvgPicture.asset(
                              'fav_location_filled'.toSvg,
                              height: 16,
                              width: 16,
                              key: const ValueKey('icon1'),
                              fit: BoxFit.cover,
                            )
                          : SvgPicture.asset(
                              'fav_location'.toSvg,
                              key: const ValueKey('icon2'),
                            ),
                    ),
                  ),
                ),
            ],
          ),
          if (!widget.isLast && !widget.canFav) ...{
            const Divider(),
            // const SizedBox(height: 10),
          },
        ],
      ),
    );
  }
}
