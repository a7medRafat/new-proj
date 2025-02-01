import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/screens/filter/filter_screen.dart';

class FloatingButton extends StatelessWidget {
  const FloatingButton(
      {super.key, this.fromBranches = false, required this.location});

  final bool fromBranches;
  final LatLng? location;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: () => Navigator.push(
          context,
          CupertinoPageRoute(
              builder: (_) => FilterScreen(
                    fromBranches: fromBranches,
                    location: location,
                  ))),
      child: SvgPicture.asset('filter'.toSvg),
    );
  }
}
