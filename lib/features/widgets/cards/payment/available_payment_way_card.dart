import 'package:flutter/material.dart';

class AvailablePaymentWayCard extends StatelessWidget {
  const AvailablePaymentWayCard(
      {super.key, required this.assetPath, this.onTap, this.selected = false});

  final String assetPath;
  final VoidCallback? onTap;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
              width: 1,
              color: selected
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).primaryColor.withValues(alpha: 0.4)),
        ),
        child: Image.asset(
          assetPath,
          height: 17,
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
