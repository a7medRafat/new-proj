import 'package:easy_localization/easy_localization.dart';
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/app_constants.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/auth/auth_cubit.dart';
import 'package:jai/cubit/general/general_cubit.dart';
import 'package:jai/cubit/reservations/reservations_cubit.dart';
import 'package:jai/cubit/reservations/reservations_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/screens/payment/payment_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/booking_table_view/date_widget.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/booking_table_view/table_position_card.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/booking_table_view/time_widget.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/pop_ups/action_done_popup.dart';
import 'package:jai/models/branch_model.dart';
import 'package:myfatoorah_flutter/myfatoorah_flutter.dart';
import 'package:quiver/strings.dart';

class TableBookingView extends StatefulWidget {
  const TableBookingView({super.key, required this.branch});
  final BranchModel branch;

  @override
  State<TableBookingView> createState() => _TableBookingViewState();
}

class _TableBookingViewState extends State<TableBookingView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  final bool _isLoading = false;
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _membersCountController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _membersCountFocus = FocusNode();
  void _focusOnFirstError() {
    if (_nameController.text.isEmpty) {
      FocusScope.of(context).requestFocus(_nameFocus);
      _scrollToField(_nameFocus);
    } else if (_phoneController.text.isEmpty) {
      FocusScope.of(context).requestFocus(_phoneFocus);
      _scrollToField(_phoneFocus);
    } else if (_membersCountController.text.isEmpty) {
      FocusScope.of(context).requestFocus(_membersCountFocus);
      _scrollToField(_membersCountFocus);
    }
  }

  void _scrollToField(FocusNode focusNode) {
    _scrollController.animateTo(
      0, // يتم الضبط حسب الحاجة للانتقال إلى الحقل المحدد
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  int? _selectedShift;
  int _tablePosition = 1;
  late MFCardPaymentView mfCardView;

  _submit() async {
    if (!_formKey.currentState!.validate()) {
      setState(() => _autoValidate = true);
      _focusOnFirstError();
      return;
    }

    if (_selectedTime == null) {
      showCustomSnackBar(tr('select_time'), context);
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();

    final cubit = ReservationsCubit.get(context);

    // if (branchCubit.branch.invoiceShare != null &&
    //     branchCubit.branch.invoiceShare != 0) {
    Navigator.push(
        context,
        CupertinoPageRoute(
            builder: (_) => PaymentScreen(
                  isReservation: true,
                  members: _membersCountController.text,
                  mfCardView: mfCardView,
                  supplierDetails: widget.branch.supplierDetails,
                  total: widget.branch.invoiceShare,
                  submitReservation: (invoiceId, paymentId) {
                    cubit.addReservation(
                      name: _nameController.text,
                      branchId: widget.branch.id,
                      date: DateFormat('y-MM-dd', 'en').format(_selectedDate),
                      membersCount: _membersCountController.text,
                      note: _notesController.text,
                      phone: _phoneController.text.startsWith('966')
                          ? _phoneController.text.replaceRange(0, 3, '')
                          : _phoneController.text,
                      shift: _selectedShift,
                      tablePosition: _tablePosition,
                      invoiceId: invoiceId,
                      paymentId: paymentId,
                      timeFrom: _selectedShift == 1
                          ? _selectedTime
                          : ('${int.parse(_selectedTime!.split(':').first)}:00:00'),
                    );
                  },
                )));
    // } else {
    //   cubit.addReservation(
    //     name: _name,
    //     branchId: branchCubit.branch.id,
    //     date: DateFormat('y-MM-dd', 'en').format(_selectedDate),
    //     membersCount: _membersCount,
    //     note: _notes,
    //     phone:
    //         _phone!.startsWith('966') ? _phone?.replaceRange(0, 3, '') : _phone,
    //     shift: _selectedShift,
    //     tablePosition: _tablePosition,
    //     timeFrom: _selectedShift == 1
    //         ? _selectedTime
    //         : ('${int.parse(_selectedTime!.split(':').first)}:00:00'),
    //   );
    // }
  }

  _getData() async {
    final user = AuthCubit.get(context).currentUser;
    _nameController.text = user?.name ?? '';
    _phoneController.text = ((user?.phone?.startsWith('966') ?? false)
            ? user?.phone?.replaceRange(0, 3, '')
            : user?.phone) ??
        '';
    final GeneralCubit cubit = GeneralCubit.get(context);
    await cubit.getGeneralData(endpoint: ApiNames.shiftTypes);
    _selectedShift = cubit.generalsData?.first.id;
  }

  @override
  void initState() {
    super.initState();
    mfCardView = MFCardPaymentView(cardViewStyle: CardView.cardViewStyle());

    _getData();
  }

  List<DateTime> getDaysFromStartOfMonth() {
    DateTime now = DateTime.now();
    DateTime firstDayOfMonth = DateTime(now.year, now.month, 1);

    List<DateTime> days = [];
    for (int i = 0; i < now.difference(firstDayOfMonth).inDays; i++) {
      // Stop one day before today
      days.add(firstDayOfMonth.add(Duration(days: i)));
    }

    return days;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      controller: _scrollController,
      child: Form(
        key: _formKey,
        autovalidateMode:
            _autoValidate ? AutovalidateMode.always : AutovalidateMode.disabled,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 12),
                DateWidget(
                  onChanged: (date) {
                    _selectedDate = date;
                    setState(() {});
                  },
                  disabledDates: getDaysFromStartOfMonth(),
                ),
                const SizedBox(height: 16),
                TimeWidget(
                  onChanged: (time) {
                    _selectedTime = time;
                    setState(() {});
                  },
                  onShiftChanged: (shift) {
                    _selectedShift = shift;
                    setState(() {});
                  },
                  selectedDate: _selectedDate,
                  // disabledTimes: const [
                  //   '12:00',
                  //   '4:00',
                  //   '1:00',
                  // ],
                ),
                const SizedBox(height: 24),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      if (widget.branch.invoiceShare != null &&
                          widget.branch.invoiceShare != 0) ...{
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .disabledColor
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            tr('table_fees', namedArgs: {
                              'amount': '${widget.branch.invoiceShare}',
                              'currency': tr('rs')
                            }),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color: ColorsManager.primaryColor,
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w400),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tr('table_refund'),
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                  fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                  fontWeight: FontWeight.w400),
                        ),
                      },
                      const SizedBox(height: 9),
                      InputFormField(
                        focusNode: _nameFocus,
                        above: true,
                        isShowRequired: true,
                        readOnly: _isLoading,
                        controller: _nameController,
                        labelText: tr('full_name'),
                        hintText: tr('enter_full_name'),
                        suffixIcon: SvgPicture.asset('user'.toSvg),
                        validator: Validator(
                          rules: [
                            RequiredRule(
                                validationMessage: tr('full_name_validation')),
                            MinLengthRule(3,
                                validationMessage:
                                    tr('full_name_min_length_validation')),
                            MaxLengthRule(50,
                                validationMessage:
                                    tr('full_name_max_length_validation')),
                            RegexRule(r"^[a-zA-Z ا-ي]+$",
                                validationMessage: tr('full_name_invalid')),
                          ],
                        ).call,
                      ),
                      const SizedBox(height: 12),
                      InputFormField(
                        focusNode: _phoneFocus,
                        controller: _phoneController,
                        above: true,
                        isShowRequired: true,
                        readOnly: _isLoading,

                        labelText: tr('phone'),
                        hintText: '543543543',
                        suffixIcon: SvgPicture.asset('phone'.toSvg),
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(9)
                        ],
                        validator: (phone) {
                          if (isBlank(phone)) {
                            return tr('phone_validation');
                          } else if (PhoneChecker.isNotValid(phone ?? '')) {
                            return tr('invalid_phone_validation');
                          } else {
                            return null;
                          }
                        },
                        // validator: Validator(
                        //   rules: [
                        //     RequiredRule(validationMessage: tr('phone_validation')),
                        //   ],
                        // ).call,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(
                            tr('table_position'),
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                    fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          TablePositionCard(
                            onTap: () => setState(() => _tablePosition = 1),
                            title: tr('inside'),
                            selected: _tablePosition == 1,
                          ),
                          const SizedBox(width: 19),
                          TablePositionCard(
                            onTap: () => setState(() => _tablePosition = 2),
                            title: tr('outside'),
                            selected: _tablePosition == 2,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      InputFormField(
                        focusNode: _membersCountFocus,
                        above: true,
                        isShowRequired: true,
                        readOnly: _isLoading,
                        controller: _membersCountController,
                        labelText: tr('members_count'),
                        hintText: '1',
                        suffixIcon: SvgPicture.asset('members'.toSvg),
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        validator: (v) {
                          if (isBlank(v)) {
                            return tr('members_count_validation');
                          } else if (num.parse(v ?? '0') == 0) {
                            return tr('members_count_zero_validation');
                          } else {
                            return null;
                          }
                        },
                      ),
                      const SizedBox(height: 12),
                      InputFormField(
                        controller: _notesController,
                        above: true,
                        readOnly: _isLoading,
                        maxLines: 3,
                        labelText: tr('notes'),
                        hintText: tr('add_notes'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                BlocConsumer<ReservationsCubit, ReservationsStates>(
                  listener: (context, state) {
                    if (state is AddReservationSuccessState) {
                      Navigator.pop(context);
                      showDialog(
                          context: context,
                          builder: (_) => ActionDonePopUp(
                                  title: tr('table_reserved_successfully',
                                      namedArgs: {
                                    'members': _membersCountController.text
                                  })));
                    } else if (state is AddReservationErrorState) {
                      showCustomSnackBar(state.message, context, isError: true);
                      if (state.statusCode == 401) {
                        Navigator.pushAndRemoveUntil(
                            context,
                            CupertinoPageRoute(
                                builder: (_) => const LoginScreen()),
                            (route) => false);
                      }
                    }
                  },
                  builder: (context, state) {
                    if (state is AddReservationLoadingState) {
                      return const AppProgressBar();
                    }
                    return CustomButton(
                      onTap: _submit,
                      title: tr('book_table'),
                      assetPath: 'booking_calendar'.toSvg,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
