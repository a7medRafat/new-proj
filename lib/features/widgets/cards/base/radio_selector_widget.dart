import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';

class RadioSelectorWidget extends StatefulWidget {
  const RadioSelectorWidget(
      {super.key, this.onTap, required this.title, this.selected = false});

  final String title;
  final bool selected;
  final Function(String)? onTap;

  @override
  State<RadioSelectorWidget> createState() => _RadioSelectorWidgetState();
}

class _RadioSelectorWidgetState extends State<RadioSelectorWidget> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => widget.onTap!(widget.title),
      child: Row(
        children: [
          SvgPicture.asset(
              (widget.selected ? 'radio_selected' : 'radio').toSvg),
          8.pw,
          Text(
            tr(widget.title),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w400),
          ),
        ],
      ),
    );
  }
}
