import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/base/radio_selector_widget.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/features/widgets/pop_ups/confirm_cancel_popup.dart';

class ChangeStatusPopUp extends StatefulWidget {
  const ChangeStatusPopUp(
      {super.key, required this.options, required this.selectedOption});

  final String selectedOption;
  final List<String> options;

  @override
  State<ChangeStatusPopUp> createState() => _ChangeStatusPopUpState();
}

class _ChangeStatusPopUpState extends State<ChangeStatusPopUp> {
  late String _selectedOption;

  @override
  void initState() {
    super.initState();
    _selectedOption = widget.selectedOption;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      contentPadding: const EdgeInsets.all(20),
      titlePadding: EdgeInsets.only(
          right: context.locale.languageCode == 'ar' ? 20 : 0,
          left: context.locale.languageCode == 'en' ? 20 : 0),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            tr('change_status'),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontSize: Dimensions.FONT_SIZE_DEFAULT,
                fontWeight: FontWeight.w700),
          ),
          const Close()
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: widget.options
            .map((option) => Column(
                  children: [
                    RadioSelectorWidget(
                      onTap: (value) async {
                        _selectedOption = value;
                        setState(() {});
                        if (option == 'cancel') {
                          await showDialog(
                              context: context,
                              builder: (_) => const ConfirmCancelPopUp());
                        }
                        if (!mounted) return;
                        Navigator.pop(context);
                      },
                      title: option,
                      selected: _selectedOption == option,
                    ),
                    if (option != 'cancel') const Divider(),
                  ],
                ))
            .toList(),
        // [
        //   RadioSelectorWidget(
        //     onTap: (value) {
        //       _selectedOption = value;
        //       setState(() {});
        //     },
        //     title: 'pending',
        //     selected: _selectedOption == 'pending',
        //   ),
        // const Divider(),
        // RadioSelectorWidget(
        //   onTap: (value) {
        //     _selectedOption = value;
        //     setState(() {});
        //   },
        //   title: 'done',
        //   selected: _selectedOption == 'done',
        // ),
        // const Divider(),
        // RadioSelectorWidget(
        //   onTap: (value) {
        //     _selectedOption = value;
        //     setState(() {});
        //   },
        //   title: 'not_attend',
        //   selected: _selectedOption == 'not_attend',
        // ),
        // const Divider(),
        // RadioSelectorWidget(
        //   onTap: (value) {
        //     _selectedOption = value;
        //     setState(() {});
        //   },
        //   title: 'cancel_reservation',
        //   selected: _selectedOption == 'cancel_reservation',
        // ),
        // ],
      ),
    );
  }
}
