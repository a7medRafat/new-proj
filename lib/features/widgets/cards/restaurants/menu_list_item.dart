import 'package:flutter/material.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';

class MenuListItem extends StatelessWidget {
  const MenuListItem(
      {super.key,
      required this.isSelected,
      required this.name,
      required this.onTab});

  final bool isSelected;
  final String name;
  final void Function()? onTab;
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTab,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(0.0, 4.0, 8.0, 4.0),
        child: Row(
          children: [
            if (isSelected)
              Container(
                width: 6.0,
                height: 24.0,
                decoration: BoxDecoration(
                    color: ColorsManager.primaryTeal,
                    borderRadius: const BorderRadiusDirectional.only(
                        topEnd: Radius.circular(8.0),
                        bottomEnd: Radius.circular(8.0))),
              ),
            const SizedBox(
              width: 23.0,
            ),
            Text(name,
                style: TextStyle(
                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                    fontWeight: FontWeight.w700,
                    color: (isSelected)
                        ? ColorsManager.primaryTeal
                        : ColorsManager.bodyLargeColor))
          ],
        ),
      ),
    );
  }
}
