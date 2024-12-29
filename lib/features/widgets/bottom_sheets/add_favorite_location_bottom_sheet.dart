import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/favorite_locations/favorite_locations_cubit.dart';
import 'package:jai/cubit/favorite_locations/favorite_locations_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';

class AddfavoriteLocationBottomSheet extends StatefulWidget {
  const AddfavoriteLocationBottomSheet(
      {super.key, required this.name, required this.lat, required this.long});

  final String name;
  final String lat;
  final String long;

  @override
  State<AddfavoriteLocationBottomSheet> createState() =>
      _AddfavoriteLocationBottomSheetState();
}

class _AddfavoriteLocationBottomSheetState
    extends State<AddfavoriteLocationBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _locationNameController = TextEditingController();
  bool _autoValidate = false;

  _submit() async {
    if (!_formKey.currentState!.validate()) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();

    final favoriteLocationsCubit cubit = favoriteLocationsCubit.get(context);

    cubit.addFavLocation(_locationNameController.text, widget.lat, widget.long);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<favoriteLocationsCubit, FavoriteLocationsStates>(
      listener: (context, state) {
        if (state is AddFavLocationErrorState) {
          if (state.statusCode == 200) {
            Navigator.pop(context, false);
            showCustomSnackBar(state.message, context, isError: false);
          } else {
            showCustomSnackBar(state.message, context,
                isError: true, isToast: true);
            if (state.statusCode == 401) {
              Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false);
            }
          }
        } else if (state is AddFavLocationSuccessState) {
          Navigator.pop(context, true);
        }
      },
      builder: (context, state) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Form(
            key: _formKey,
            autovalidateMode: _autoValidate
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            child: Container(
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
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              SvgPicture.asset('location_circle'.toSvg),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  widget.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                          fontSize: Dimensions
                                              .FONT_SIZE_EXTRA_HIGH_LARGE,
                                          fontWeight: FontWeight.w700),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 10),
                            ],
                          ),
                        ),
                      ),
                      const Close(),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InputFormField(
                          controller: _locationNameController,
                          above: true,
                          isShowRequired: true,
                          // readOnly: _isLoading,
                          labelText: tr('name'),
                          hintText: tr('enter_location_name'),
                          validator: Validator(
                            rules: [
                              RequiredRule(
                                  validationMessage:
                                      tr('location_name_validation')),
                            ],
                          ).call,
                        ),
                        const SizedBox(height: 12),
                        Column(
                          children: [
                            const SizedBox(height: 20),
                            state is! AddFavLocationLoadingState
                                ? CustomButton(
                                    onTap: _submit,
                                    title: tr('confirm'),
                                  )
                                : Center(
                                    child: const AppProgressBar(),
                                  ),
                            const SizedBox(height: 20),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 38),
                  SizedBox(
                    height: MediaQuery.viewInsetsOf(context).bottom,
                  )
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
