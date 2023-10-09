import 'package:flutter/material.dart';

class AvailablePaymentWayCard extends StatelessWidget {
  const AvailablePaymentWayCard({super.key, required this.assetPath});

  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(5),
        border:
            Border.all(color: Theme.of(context).primaryColor.withOpacity(0.4)),
      ),
      child: Image.asset(
        assetPath,
        height: 17,
        fit: BoxFit.cover,
      ),
    );
  }
}
