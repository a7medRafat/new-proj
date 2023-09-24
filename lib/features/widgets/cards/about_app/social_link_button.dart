import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class SocialLinkButton extends StatelessWidget {
  const SocialLinkButton({super.key, required this.assetPath, this.onTap});

  final String assetPath;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: Theme.of(context).primaryColor,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFF5E9DD)),
        ),
        alignment: Alignment.center,
        child: SvgPicture.asset(assetPath),
      ),
    );
  }
}
