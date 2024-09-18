import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flrx_validator/flrx_validator.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/cars/car_cubit.dart';
import 'package:jai/cubit/cars/cars_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/features/widgets/pop_ups/take_photo_pop_up.dart';
import 'package:jai/models/image_model.dart';
import 'package:pin_code_text_field/pin_code_text_field.dart';
import 'package:quiver/strings.dart';

class EditCarBottomSheet extends StatefulWidget {
  const EditCarBottomSheet({super.key});

  @override
  State<EditCarBottomSheet> createState() => _EditCarBottomSheetState();
}

class _EditCarBottomSheetState extends State<EditCarBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  final TextEditingController _plateCharactersController =
      TextEditingController();
  bool _plateCharactersNotSet = false;
  bool _imagesNotSet = false;
  int pinLength = 3;
  bool hasError = false;
  String? _carType;
  String? _carColor;
  String? _carPlateNumbers;
  final List<XFile> _images = [];
  final List<ImageModel> _uploadedImages = [];

  _submit() async {
    if (!_formKey.currentState!.validate() ||
        (_images.isEmpty && _uploadedImages.isEmpty) ||
        isBlank(_plateCharactersController.text)) {
      if (!_autoValidate) setState(() => _autoValidate = true);
      if (isBlank(_plateCharactersController.text)) {
        if (!_plateCharactersNotSet) {
          setState(() => _plateCharactersNotSet = true);
        }
      }
      if (_images.isEmpty && _uploadedImages.isEmpty) {
        if (!_imagesNotSet) {
          setState(() => _imagesNotSet = true);
        }
      }
      return;
    }

    _formKey.currentState?.save();
    FocusScope.of(context).unfocus();
    if (_plateCharactersController.text.length < 2 ||
        ((_carPlateNumbers?.length ?? 0) < 3) ||
        (_carPlateNumbers?.length ?? 0) > 12) {
      showCustomSnackBar(tr('car_plate_validation'), context, isToast: true);
      return;
    }

    final CarCubit cubit = CarCubit.get(context);
    cubit.editCar(
      type: _carType ?? '',
      color: _carColor ?? '',
      plate: '${_plateCharactersController.text} $_carPlateNumbers',
      images: _images,
    );
  }

  void _removeSelectedImage(index) {
    if (_uploadedImages.length + _images.length == 1) {
      showCustomSnackBar(tr('delete_car_images_validation'), context,
          isError: true, isToast: true);
      return;
    }
    setState(() => _images.removeAt(index));
  }

  _removeUploadedImage(int id) {
    if (_uploadedImages.length == 1) {
      showCustomSnackBar(tr('delete_car_images_validation'), context,
          isError: true, isToast: true);
      return;
    }
    final CarCubit cubit = CarCubit.get(context);
    cubit.deleteCarImage(id);
    _uploadedImages.removeWhere((image) => image.id == id);
    setState(() {});
  }

  Future<void> _pickMultiImages() async {
    Navigator.pop(context);
    final pFile = await ImagePicker().pickMultiImage(imageQuality: 10);
    if (pFile.isNotEmpty) {
      for (int i = 0; i < pFile.length; i++) {
        if (_images.length < 5) {
          if (_isImageSizeValid(File(pFile[i].path))) {
            _images.add(XFile(pFile[i].path));

            _imagesNotSet = false;
            if (mounted) setState(() {});
          } else {
            if (!mounted) return;
            showCustomSnackBar(tr('image_size_validation'), context,
                isError: true, isToast: true);
            return;
          }
        } else {
          if (!mounted) return;
          showCustomSnackBar(tr('image_count_validation'), context,
              isError: true, isToast: true);
          return;
        }
      }
    }
  }

  Future<void> _takeMultiImage() async {
    Navigator.pop(context);
    final pFile = await ImagePicker()
        .pickImage(source: ImageSource.camera, imageQuality: 10);
    if (pFile != null) {
      if (_isImageSizeValid(File(pFile.path))) {
        _images.add(XFile(pFile.path));
        _imagesNotSet = false;
        if (mounted) setState(() {});
      } else {
        if (!mounted) return;
        showCustomSnackBar(tr('image_size_validation'), context,
            isError: true, isToast: true);
        return;
      }
    }
  }

  _putMultiImage() async {
    await showDialog(
      context: context,
      builder: (context) => TakePhotoPopUp(
        pickImageOnPressed: _pickMultiImages,
        takeImageOnPressed: _takeMultiImage,
      ),
    );
    setState(() {});
  }

  bool _isImageSizeValid(File imageFile) {
    const int maxSize = 5 * 1024 * 1024;
    int imageSize = imageFile.lengthSync();

    return imageSize <= maxSize;
  }

  @override
  void initState() {
    super.initState();

    final CarCubit cubit = CarCubit.get(context);
    _plateCharactersController.text = cubit.car.plate?.split(' ').first ?? '';
    _carColor = cubit.car.color ?? '';
    _carType = cubit.car.type ?? '';
    _carPlateNumbers = cubit.car.plate?.split(' ').last ?? '';
    if (_uploadedImages.isEmpty) {
      _uploadedImages.addAll(cubit.car.images ?? []);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: BlocConsumer<CarCubit, CarsStates>(
        listener: (context, state) {
          if (state is EditCarErrorState) {
            showCustomSnackBar(state.error, context,
                isError: true, isToast: true);
            if (state.statusCode == 401) {
              Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false);
            }
          } else if (state is EditCarSuccessState) {
            showCustomSnackBar(state.message, context,
                isError: false, isToast: true);
            Navigator.pop(context);
          }
        },
        builder: (context, state) {
          return Form(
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
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Close(),
                        ],
                      ),
                      Text(
                        tr('add_car'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                            fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  4.ph,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InputFormField(
                          above: true,
                          isShowRequired: true,
                          readOnly: state is EditCarLoadingState,
                          initialValue: _carType,
                          labelText: tr('car_type'),
                          hintText: tr('enter_car_type'),
                          onSaved: (carType) => _carType = carType,
                          validator: Validator(
                            rules: [
                              RequiredRule(
                                  validationMessage: tr('car_type_validation')),
                              MaxLengthRule(25,
                                  validationMessage:
                                      tr('car_type_max_length_validation')),
                            ],
                          ).call,
                        ),
                        12.ph,
                        InputFormField(
                          above: true,
                          isShowRequired: true,
                          readOnly: state is EditCarLoadingState,
                          initialValue: _carColor,
                          labelText: tr('car_color'),
                          hintText: tr('enter_car_color'),
                          onSaved: (carColor) => _carColor = carColor,
                          validator: Validator(
                            rules: [
                              RequiredRule(
                                  validationMessage:
                                      tr('car_color_validation')),
                              MinLengthRule(3,
                                  validationMessage:
                                      tr('car_color_min_length_validation')),
                              MaxLengthRule(25,
                                  validationMessage:
                                      tr('car_color_max_length_validation')),
                              RegexRule(
                                  r"^[\u0621-\u064A\u0660-\u0669a-zA-Z]+$",
                                  validationMessage: tr('color_invalid')),
                            ],
                          ).call,
                        ),
                        12.ph,
                        Row(
                          children: [
                            Text(
                              tr('car_plate'),
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                      fontWeight: FontWeight.w700),
                            ),
                            2.pw,
                            Text(
                              '*',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelMedium
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                      fontWeight: FontWeight.w400),
                            ),
                          ],
                        ),
                        4.ph,
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                PinCodeTextField(
                                  controller: _plateCharactersController,
                                  defaultBorderColor: Colors.transparent,
                                  hasTextBorderColor: Colors.transparent,
                                  maxLength: pinLength,
                                  hasError: hasError,
                                  pinBoxColor:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  pinBoxRadius: 8,
                                  pinBoxBorderWidth: 1,
                                  onTextChanged: (text) {
                                    hasError = false;
                                    _plateCharactersNotSet = false;
                                    print(
                                        'asjdlaskhdlk ${_plateCharactersController.text}');
                                    // WidgetsBinding.instance.addPostFrameCallback((timeStamp) {setState(() {
                                    // });});
                                  },
                                  onDone: (text) {},
                                  pinBoxWidth: 60.w,
                                  pinBoxHeight: 48.h,
                                  wrapAlignment: WrapAlignment.spaceBetween,
                                  pinTextStyle: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                          fontWeight: FontWeight.w400,
                                          fontSize: Dimensions.FONT_SIZE_LARGE),
                                  pinTextAnimatedSwitcherTransition:
                                      ProvidedPinBoxTextAnimation
                                          .scalingTransition,
                                  pinTextAnimatedSwitcherDuration:
                                      const Duration(milliseconds: 300),
                                  textDirection: TextDirection.rtl,
                                  keyboardType: TextInputType.text,
                                ),
                                if (_plateCharactersNotSet) ...{
                                  8.ph,
                                  Text(
                                    tr('car_plate_characters_validation'),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_SMALL,
                                            fontWeight: FontWeight.w400),
                                  ),
                                },
                              ],
                            ),
                            2.pw,
                            Expanded(
                              child: InputFormField(
                                readOnly: state is EditCarLoadingState,
                                onSaved: (carPlateNumbers) =>
                                    _carPlateNumbers = carPlateNumbers,
                                initialValue: _carPlateNumbers,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly
                                ],
                                validator: Validator(
                                  rules: [
                                    RequiredRule(
                                        validationMessage:
                                            tr('car_plate_numbers_validation')),
                                    // MaxLengthRule(4,
                                    //     validationMessage: tr(
                                    //         'car_plate_max_length_validation')),
                                  ],
                                ).call,
                              ),
                            ),
                          ],
                        ),
                        12.ph,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Text(
                                  tr('car_images'),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyLarge
                                      ?.copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w700),
                                ),
                                2.pw,
                                Text(
                                  '*',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelMedium
                                      ?.copyWith(
                                          fontSize:
                                              Dimensions.FONT_SIZE_DEFAULT,
                                          fontWeight: FontWeight.w400),
                                ),
                              ],
                            ),
                            Text(
                              '${tr('count')}: ${5 - _images.length - _uploadedImages.length}',
                              style: Theme.of(context)
                                  .textTheme
                                  .displayMedium
                                  ?.copyWith(
                                      fontSize: Dimensions.FONT_SIZE_DEFAULT,
                                      fontWeight: FontWeight.w400),
                            ),
                          ],
                        ),
                        4.ph,
                        if (_uploadedImages.isNotEmpty) ...{
                          SizedBox(
                            height: 48.h,
                            child: ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              scrollDirection: Axis.horizontal,
                              itemCount: _uploadedImages.length,
                              itemBuilder: (BuildContext context, int i) {
                                return InkWell(
                                  onTap: () => _removeUploadedImage(
                                      _uploadedImages[i].id!),
                                  child: Row(
                                    children: [
                                      7.pw,
                                      Stack(
                                        children: [
                                          CachedNetworkImage(
                                            imageUrl:
                                                _uploadedImages[i].imagePath ??
                                                    '',
                                            width: 60.w,
                                            height: 48.h,
                                            fit: BoxFit.cover,
                                            imageBuilder:
                                                (context, imageProvider) =>
                                                    Container(
                                              width: 60.w,
                                              height: 48.h,
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                image: DecorationImage(
                                                  image: imageProvider,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                            progressIndicatorBuilder: (context,
                                                    url, downloadProgress) =>
                                                const CupertinoActivityIndicator(),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(Icons.close,
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .secondary),
                                          )
                                        ],
                                      ),
                                      7.pw,
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          20.ph,
                        },
                        _images.isEmpty && _uploadedImages.isEmpty
                            ? InkWell(
                                onTap: _putMultiImage,
                                child: SvgPicture.asset(
                                  'add_image'.toSvg,
                                  width: 60.w,
                                  height: 48.h,
                                ),
                              )
                            : Row(
                                children: [
                                  if ((_images.isNotEmpty ||
                                          _uploadedImages.isNotEmpty) &&
                                      _images.length <
                                          (5 - _uploadedImages.length)) ...{
                                    InkWell(
                                      onTap: _putMultiImage,
                                      child: SvgPicture.asset(
                                        'add_image'.toSvg,
                                        width: 60.w,
                                        height: 48.h,
                                      ),
                                    ),
                                  },
                                  10.pw,
                                  Expanded(
                                    child: SizedBox(
                                      height: 48.h,
                                      child: ListView.builder(
                                        physics: const BouncingScrollPhysics(),
                                        scrollDirection: Axis.horizontal,
                                        itemCount: _images.length,
                                        itemBuilder:
                                            (BuildContext context, int i) {
                                          return InkWell(
                                            onTap: () =>
                                                _removeSelectedImage(i),
                                            child: Row(
                                              children: [
                                                7.pw,
                                                Stack(
                                                  children: [
                                                    ClipRRect(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              14),
                                                      child: Image.file(
                                                        File(_images[i].path),
                                                        width: 60.w,
                                                        height: 48.h,
                                                        fit: BoxFit.cover,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              4),
                                                      child: Icon(Icons.close,
                                                          color:
                                                              Theme.of(context)
                                                                  .colorScheme
                                                                  .secondary),
                                                    )
                                                  ],
                                                ),
                                                7.pw,
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                        10.ph,
                        if (_imagesNotSet && _uploadedImages.isEmpty) ...{
                          8.ph,
                          Text(
                            tr('car_images_validation'),
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    fontSize: Dimensions.FONT_SIZE_SMALL,
                                    fontWeight: FontWeight.w400),
                          ),
                        },
                        20.ph,
                        state is EditCarLoadingState
                            ? Center(
                                child: Platform.isAndroid
                                    ? const CircularProgressIndicator()
                                    : const CupertinoActivityIndicator(),
                              )
                            : Column(
                                children: [
                                  20.ph,
                                  CustomButton(
                                    onTap: _submit,
                                    title: tr('save'),
                                  ),
                                  8.ph,
                                  CustomButton(
                                    onTap: () => Navigator.pop(context),
                                    title: tr('cancel'),
                                    color: Theme.of(context)
                                        .colorScheme
                                        .background,
                                    textStyle: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_LARGE,
                                            fontWeight: FontWeight.w700),
                                  ),
                                  20.ph,
                                ],
                              ),
                      ],
                    ),
                  ),
                  38.ph,
                  MediaQuery.of(context).viewInsets.bottom.ph,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
