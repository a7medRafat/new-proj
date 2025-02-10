import 'package:flutter/material.dart';

class StatusCard extends StatelessWidget {
  const StatusCard(
      {super.key, required this.title, this.textStyle, required this.color});

  final String title;
  final TextStyle? textStyle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        title,
        style: textStyle,
      ),
    );
  }
}
