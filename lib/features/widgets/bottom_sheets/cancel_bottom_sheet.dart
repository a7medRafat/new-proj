import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/features/widgets/pop_ups/action_done_popup.dart';
import 'package:quiver/strings.dart';

class CancelBottomSheet extends StatefulWidget {
  const CancelBottomSheet({super.key, this.isReservation = false});
  final bool isReservation;

  @override
  State<CancelBottomSheet> createState() => _CancelBottomSheetState();
}

class _CancelBottomSheetState extends State<CancelBottomSheet> {
  String? _selectedOption;
  bool _validation = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(16),
        ),
        color: Theme.of(context).cardColor,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                child: Row(
                  children: [
                    SvgPicture.asset('cancel'.toSvg),
                    6.pw,
                    Text(
                      tr('cancel_reason'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_LARGE,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const Close(),
            ],
          ),
          const Divider(),
          12.ph,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                // if (widget.isReservation) ...{
                //   RadioSelectorWidget(
                //     onTap: (value) {
                //       _validation = false;
                //       _selectedOption = value;
                //       setState(() {});
                //     },
                //     title: 'not_able_attend',
                //     selected: _selectedOption == 'not_able_attend',
                //   ),
                //   10.ph,
                //   RadioSelectorWidget(
                //     onTap: (value) {
                //       _validation = false;
                //       _selectedOption = value;
                //       setState(() {});
                //     },
                //     title: 'change_reservation_time',
                //     selected: _selectedOption == 'change_reservation_time',
                //   ),
                // } else ...{
                //   RadioSelectorWidget(
                //     onTap: (value) {
                //       _validation = false;
                //       _selectedOption = value;
                //       setState(() {});
                //     },
                //     title: 'wrong_food',
                //     selected: _selectedOption == 'wrong_food',
                //   ),
                //   10.ph,
                //   RadioSelectorWidget(
                //     onTap: (value) {
                //       _validation = false;
                //       _selectedOption = value;
                //       setState(() {});
                //     },
                //     title: 'too_much_time_deliver',
                //     selected: _selectedOption == 'too_much_time_deliver',
                //   ),
                // },
                // 10.ph,
                // RadioSelectorWidget(
                //   onTap: (value) {
                //     _validation = false;
                //     _selectedOption = value;
                //     setState(() {});
                //   },
                //   title: 'other_reasons',
                //   selected: _selectedOption == 'other_reasons',
                // ),
                if (_validation) ...{
                  12.ph,
                  Text(
                    tr('select_reason'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w700),
                  ),
                },
                34.ph,
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        onTap: () {
                          if (isBlank(_selectedOption)) {
                            if (_validation) return;
                            _validation = true;
                            setState(() {});
                            return;
                          }
                          Navigator.pop(context, true);

                          showDialog(
                              context: context,
                              builder: (_) => ActionDonePopUp(
                                    title: tr(
                                      'canceled_successfully',
                                      namedArgs: {
                                        'type': widget.isReservation
                                            ? tr('reservation')
                                            : tr('order'),
                                      },
                                    ),
                                  ));
                          // final snackBar = SnackBar(
                          //   content: Center(
                          //     child: Text(
                          //       tr(
                          //         'canceled_successfully',
                          //         namedArgs: {
                          //           'type': widget.isReservation
                          //               ? tr('reservation')
                          //               : tr('order'),
                          //         },
                          //       ),
                          //       style: Theme.of(context)
                          //           .textTheme
                          //           .displaySmall
                          //           ?.copyWith(
                          //               fontSize: Dimensions.FONT_SIZE_LARGE,
                          //               fontWeight: FontWeight.w400),
                          //     ),
                          //   ),
                          //   backgroundColor: Theme.of(context).primaryColor,
                          //   behavior: SnackBarBehavior.floating,
                          //   shape: const StadiumBorder(),
                          // );
                          // ScaffoldMessenger.of(context).showSnackBar(snackBar);
                        },
                        hasVibration: true,
                        title: tr('confirm'),
                      ),
                    ),
                    12.pw,
                    Expanded(
                      child: CustomButton(
                        onTap: () => Navigator.pop(context),
                        title: tr('back'),
                        color: Theme.of(context).colorScheme.background,
                        textStyle: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_LARGE,
                                fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                34.ph,
              ],
            ),
          ),
        ],
      ),
    );
  }
}
