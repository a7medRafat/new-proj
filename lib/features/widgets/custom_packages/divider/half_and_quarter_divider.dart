import 'package:flutter/material.dart';

class HalfAndQuarterDivider extends StatelessWidget {
  const HalfAndQuarterDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 3 / 4,
      child: const Divider(height: 0),
    );
  }
}
