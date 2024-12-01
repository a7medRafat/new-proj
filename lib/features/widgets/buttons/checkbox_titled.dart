import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class CheckboxTitled extends StatelessWidget {
  const CheckboxTitled(
      {super.key, required this.title, this.onTap, this.selected = false});

  final bool selected;
  final String title;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            height: 16,
            width: 16,
            decoration: BoxDecoration(
              color: selected
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).cardColor,
              border: selected
                  ? null
                  : Border.all(
                      color: Theme.of(context).dividerTheme.color ??
                          Colors.transparent),
              borderRadius: BorderRadius.circular(4),
            ),
            child: selected ? SvgPicture.asset('check'.toSvg) : null,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_SMALL,
                  fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }
}
