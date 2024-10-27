import 'package:flutter/material.dart';

class HalfAndQuarterDivider extends StatelessWidget {
  const HalfAndQuarterDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width * 3 / 4,
      child: const Divider(height: 0),
    );
  }
}
