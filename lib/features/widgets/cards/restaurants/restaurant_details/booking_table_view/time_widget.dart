import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/general/general_states.dart';
import 'package:jai/features/widgets/custom_tab_bar/custom_tab_bar.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';

class TimeWidget extends StatefulWidget {
  const TimeWidget(
      {super.key,
      this.onChanged,
      this.onShiftChanged,
      this.disabledTimes,
      this.selectedDate});

  final Function(String)? onChanged;
  final Function(int)? onShiftChanged;
  final List<String>? disabledTimes;
  final DateTime? selectedDate;

  @override
  State<TimeWidget> createState() => _TimeWidgetState();
}

class _TimeWidgetState extends State<TimeWidget> {
  List<String>? tabs;

  int? _tmpShiftId;
  final List<String> _times = [];
  final List<String> _selectedTimes = [];

  @override
  void initState() {
    super.initState();
    for (int time = 1; time <= 11; time++) {
      _times.add('$time:00');
    }
    _times.insert(0, '12:00');
  }

  bool _validationOnTime(String time) {
    final DateTime now = DateTime.now();
    // Parse the time string into a DateTime object, assuming it's for today.
    final DateFormat formatter = DateFormat('h');
    DateTime timeToCompare;

    try {
      timeToCompare =
          formatter.parse(time, true).toUtc(); // Parse without a date
      // If a selectedDate is provided, use its date with the time's hour and minute
      if (widget.selectedDate != null) {
        timeToCompare = DateTime(
            widget.selectedDate!.year,
            widget.selectedDate!.month,
            widget.selectedDate!.day,
            timeToCompare.hour,
            timeToCompare.minute);
      } else {
        // No selectedDate provided, use today's date
        timeToCompare = DateTime(now.year, now.month, now.day,
            timeToCompare.hour, timeToCompare.minute);
      }

      // Adjust for shift, if necessary. For example, you might need to add 12 hours if your shift starts in the afternoon.
      if (_tmpShiftId == 2) {
        // Assuming _tmpShiftId == 2 is for PM times
        timeToCompare = timeToCompare.add(const Duration(hours: 12));
      }
    } catch (e) {
      // Handle parsing error, if necessary
      return false;
    }

    // Disable the time if it's in the past
    return timeToCompare.isBefore(now);
  }

  @override
  Widget build(BuildContext context) {
    final generalCubit = GeneralCubit.get(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              tr('booking_time'),
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 2),
            Text(
              '*',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                  fontWeight: FontWeight.w400),
            ),
          ],
        ),
        const SizedBox(width: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocConsumer<GeneralCubit, GeneralStates>(
                listener: (context, state) {
                  if (state is GetDataErrorState) {
                    showCustomSnackBar(state.message, context, isError: true);
                    tabs = [];
                  }
                  if (state is GetDataSuccessState) {
                    tabs = [];
                    generalCubit.generalsData?.forEach((shift) {
                      tabs?.add(shift.data!);
                    });
                  }
                },
                builder: (context, state) {
                  if (state is GetDataLoadingState) {
                    return const AppProgressBar();
                  }
                  return Center(
                    child: SizedBox(
                        width: MediaQuery.sizeOf(context).width / 2,
                        child: CustomTabBar(
                          onTap: (value) {
                            final tmpShiftName = tabs![value];
                            _tmpShiftId = generalCubit.generalsData
                                ?.firstWhere((shift) =>
                                    shift.data?.toLowerCase() ==
                                    tmpShiftName.toLowerCase())
                                .id;
                            setState(() {});
                            widget.onShiftChanged!(_tmpShiftId!);
                          },
                          tabs: tabs!,
                          tabColor: ColorsManager.primaryColor,
                        )),
                  );
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 28,
                child: Builder(
                  builder: (context) {
                    final availableTimes = _times
                        .where((time) =>
                            !(widget.disabledTimes?.contains(time) ?? false) &&
                            !_validationOnTime(time))
                        .toList();

                    if (availableTimes.isEmpty) {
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

                    return ListView(
                      physics: const BouncingScrollPhysics(),
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      children: availableTimes
                          .map((time) => TimeCard(
                                time: time,
                                isDisabled:
                                    widget.disabledTimes?.contains(time) ??
                                        false || _validationOnTime(time),
                                selected: _selectedTimes.contains(time),
                                onSelect: (selectedTime) {
                                  if (_selectedTimes.contains(selectedTime)) {
                                    _selectedTimes
                                        .removeWhere((e) => e == selectedTime);
                                  } else if (_selectedTimes.length == 1) {
                                    _selectedTimes.removeAt(0);
                                    _selectedTimes.add(selectedTime);
                                  } else {
                                    _selectedTimes.add(selectedTime);
                                  }
                                  setState(() {});
                                  if (_selectedTimes.isNotEmpty) {
                                    widget.onChanged
                                        ?.call(_selectedTimes.first);
                                  }
                                },
                              ))
                          .toList(),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TimeCard extends StatelessWidget {
  const TimeCard(
      {super.key,
      required this.time,
      this.selected = false,
      this.isDisabled = false,
      required this.onSelect});
  final String time;
  final bool selected;
  final bool isDisabled;
  final Function(String) onSelect;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: isDisabled ? null : () => onSelect(time),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: isDisabled
                    ? Theme.of(context)
                        .colorScheme
                        .surface
                        .withValues(alpha: 0.2)
                    : selected
                        ? ColorsManager.primaryTeal
                        : ColorsManager.surface),
            alignment: Alignment.center,
            child: Text(
              time,
              style: (isDisabled
                      ? Theme.of(context).textTheme.bodyMedium
                      : selected
                          ? Theme.of(context).textTheme.displaySmall
                          : Theme.of(context).textTheme.bodyLarge)
                  ?.copyWith(
                      fontSize: Dimensions.FONT_SIZE_SMALL,
                      fontWeight: FontWeight.w400),
            ),
          ),
          if (isDisabled) SvgPicture.asset('disabled'.toSvg),
        ],
      ),
    );
  }
}
