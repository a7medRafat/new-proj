import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class LocationCard extends StatefulWidget {
  const LocationCard(
      {super.key,
      required this.assetPath,
      required this.title,
      this.isLast = false,
      this.canFav = false,
      this.onTap});

  final String assetPath;
  final String title;
  final bool canFav;
  final bool isLast;
  final VoidCallback? onTap;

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
                  10.pw,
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
                    setState(() {});
                  },
                  child: SvgPicture.asset(
                      (_fav ? 'fav_location_filled' : 'fav_location').toSvg),
                ),
            ],
          ),
          if (!widget.isLast) ...{
            const Divider(),
            10.ph,
          },
        ],
      ),
    );
  }
}
