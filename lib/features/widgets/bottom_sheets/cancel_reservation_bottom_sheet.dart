import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/cubit/reservations/reservation_cubit.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/cubit/reservations/reservations_states.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/radio_selector_widget.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/features/widgets/pop_ups/action_done_popup.dart';

class CancelReservationBottomSheet extends StatefulWidget {
  const CancelReservationBottomSheet({super.key, this.isReservation = false});
  final bool isReservation;

  @override
  State<CancelReservationBottomSheet> createState() =>
      _CancelReservationBottomSheetState();
}

class _CancelReservationBottomSheetState
    extends State<CancelReservationBottomSheet> {
  int? _selectedOption;
  bool _validation = false;

  @override
  void initState() {
    super.initState();
    _getData();
  }

  _getData() async {
    final GeneralCubit cubit = GeneralCubit.get(context);

    cubit.getCancelReasons(widget.isReservation ? 2 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final reservationsCubit = ReservationsCubit.get(context);
    final reservationCubit = ReservationCubit.get(context);
    final generalCubit = GeneralCubit.get(context);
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
                BlocConsumer<GeneralCubit, GeneralStates>(
                  listener: (context, state) {
                    if (state is GetCancelReasonsErrorState) {
                      showCustomSnackBar(state.error, context);
                    }
                  },
                  builder: (context, state) {
                    if (state is GetCancelReasonsLoadingState) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Platform.isAndroid
                              ? const CircularProgressIndicator()
                              : const CupertinoActivityIndicator(),
                        ),
                      );
                    } else if (generalCubit.cancelReasons?.isEmpty ?? true) {
                      return Center(
                        child: Text(
                          tr('no_data'),
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_LARGE,
                                  fontWeight: FontWeight.w700),
                        ),
                      );
                    }

                    return Column(
                      children: generalCubit.cancelReasons!
                          .map(
                            (reason) => Column(
                              children: [
                                RadioSelectorWidget(
                                  onTap: (value) {
                                    _validation = false;
                                    _selectedOption = value;
                                    setState(() {});
                                  },
                                  title: reason.reason ?? '',
                                  selected: _selectedOption == reason.id,
                                  id: reason.id!,
                                ),
                                10.ph,
                              ],
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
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
                BlocConsumer<ReservationCubit, ReservationsStates>(
                  listener: (context, state) {
                    if (state is CancelReservationErrorState) {
                      showCustomSnackBar(state.error, context);
                    } else if (state is CancelReservationSuccessState) {
                      reservationsCubit.getReservations();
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
                    }
                  },
                  builder: (context, state) {
                    if (state is CancelReservationLoadingState) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: Platform.isAndroid
                              ? const CircularProgressIndicator()
                              : const CupertinoActivityIndicator(),
                        ),
                      );
                    }
                    return Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            onTap: () async {
                              if (_selectedOption == null) {
                                if (_validation) return;
                                _validation = true;
                                setState(() {});
                                return;
                              }
                              reservationCubit
                                  .cancelReservation(_selectedOption!);
                            },
                            hasVibration: true,
                            title: tr('confirm'),
                          ),
                        ),
                        12.pw,
                        Expanded(
                          child: CustomButton(
                            onTap: () => Navigator.pop(context, false),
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
                    );
                  },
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
