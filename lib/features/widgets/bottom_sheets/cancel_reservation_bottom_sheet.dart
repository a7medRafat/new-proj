import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/cubit/reservations/reservation_cubit.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/cubit/reservations/reservations_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/radio_selector_widget.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/features/widgets/pop_ups/action_done_popup.dart';

class CancelReservationBottomSheet extends StatefulWidget {
  const CancelReservationBottomSheet({super.key});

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

    cubit.getCancelReasons(ApiNames.getReservationCancelReasons, 2);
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
                    const SizedBox(width: 6),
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
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                BlocConsumer<GeneralCubit, GeneralStates>(
                  listener: (context, state) {
                    if (state is GetCancelReasonsErrorState) {
                      showCustomSnackBar(state.message, context, isToast: true);
                    }
                  },
                  builder: (context, state) {
                    if (state is GetCancelReasonsLoadingState) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: const AppProgressBar(),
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
                                const SizedBox(height: 10),
                              ],
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
                if (_validation) ...{
                  const SizedBox(height: 12),
                  Text(
                    tr('select_reason'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontSize: Dimensions.FONT_SIZE_DEFAULT,
                        fontWeight: FontWeight.w700),
                  ),
                },
                const SizedBox(height: 34),
                BlocConsumer<ReservationCubit, ReservationsStates>(
                  listener: (context, state) {
                    if (state is CancelReservationErrorState) {
                      showCustomSnackBar(state.message, context, isToast: true);
                      if (state.statusCode == 401) {
                        Navigator.pushAndRemoveUntil(
                            context,
                            CupertinoPageRoute(
                                builder: (_) => const LoginScreen()),
                            (route) => false);
                      }
                    } else if (state is CancelReservationSuccessState) {
                      reservationsCubit.getReservations();
                      Navigator.pop(context, true);
                      showDialog(
                          context: context,
                          builder: (_) => ActionDonePopUp(
                                title: tr(
                                  'canceled_successfully',
                                  namedArgs: {
                                    'type': tr('reservation'),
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
                          child: const AppProgressBar(),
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
                              reservationCubit.cancelReservation(
                                  _selectedOption!,
                                  reservationCubit.reservation.id);
                            },
                            hasVibration: true,
                            title: tr('confirm'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: CustomButton(
                            onTap: () => Navigator.pop(context, false),
                            title: tr('back'),
                            color: ColorsManager.surface,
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
                const SizedBox(height: 34),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
