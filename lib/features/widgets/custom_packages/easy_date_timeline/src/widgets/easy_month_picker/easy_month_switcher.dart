import 'package:flutter/material.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/custom_packages/easy_date_timeline/src/properties/easy_header_props.dart';

import '../../models/models.dart';
import '../../utils/utils.dart';

/// A widget that displays a button for switching to the previous or next month.
class EasyMonthSwitcher extends StatefulWidget {
  const EasyMonthSwitcher({
    super.key,
    required this.locale,
    required this.value,
    this.headerProps,
    this.onMonthChange,
    this.onYearChange,
    required this.selectedYear,
    this.showSwitcherYear = false,
    this.style,
  });

  /// A `String` that represents the locale code to use for formatting the month name in the switcher.
  final String locale;

  /// The currently selected month.
  final EasyMonth? value;

  /// A callback function that is called when the selected month changes.
  final OnMonthChangeCallBack? onMonthChange;

  /// A callback function that is called when the selected year changes.
  final Function(int)? onYearChange;

  /// The text style applied to the month string.
  final TextStyle? style;

  /// A `Boolean` that makes year appears in switcher if I need.
  final bool showSwitcherYear;

  final EasyHeaderProps? headerProps;

  final int selectedYear;

  @override
  State<EasyMonthSwitcher> createState() => _EasyMonthSwitcherState();
}

class _EasyMonthSwitcherState extends State<EasyMonthSwitcher> {
  List<EasyMonth> _yearMonths = [];
  int _currentMonth = 0;
  @override
  void initState() {
    super.initState();
    _yearMonths = EasyDateUtils.getYearMonths(DateTime.now(), widget.locale);
    _currentMonth = widget.value != null ? ((widget.value!.vale - 1)) : 0;
  }

  bool get _isLastMonth => _currentMonth == _yearMonths.length - 1;
  bool get _isFirstMonth => _currentMonth == DateTime.now().month - 1;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        12.pw,
        IconButton(
          onPressed: () {
            if (_isFirstMonth && widget.selectedYear == DateTime.now().year) {
              return;
            }
            if (_currentMonth <= 0) {
              _currentMonth = 12;
            }
            _currentMonth--;
            widget.onMonthChange?.call(_yearMonths[_currentMonth]);
            if (_currentMonth == 11) {
              widget.onYearChange!(widget.selectedYear - 1);
            }
          },
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: (_isFirstMonth && widget.selectedYear == DateTime.now().year)
                ? Colors.grey
                : null,
          ),
        ),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.showSwitcherYear
                  ? EasyDateFormatter.customFormat(
                      widget.headerProps!.selectedDateFormat.formatter,
                      DateTime(widget.selectedYear, _currentMonth + 1),
                      widget.locale,
                    )
                  : _yearMonths[_currentMonth].name,
              textAlign: TextAlign.center,
              style: widget.style,
            ),
          ),
        ),
        IconButton(
          onPressed: () {
            // if (_isLastMonth) {
            //   return;
            // }
            _currentMonth = (_currentMonth + 1) % 12;
            widget.onMonthChange?.call(_yearMonths[_currentMonth]);
            if (_currentMonth == 0) {
              widget.onYearChange!(widget.selectedYear + 1);
            }
          },
          icon: const Icon(
            Icons.arrow_forward_ios_rounded,
            // color: _isLastMonth ? Colors.grey : null,
          ),
        ),
        12.pw,
      ],
    );
  }
}
