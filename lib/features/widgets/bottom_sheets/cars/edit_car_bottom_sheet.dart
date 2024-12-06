import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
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
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/cars/cars_cubit.dart';
import 'package:jai/cubit/cars/cars_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/form_widgets/input_form_field.dart';
import 'package:jai/features/widgets/form_widgets/simple_dropdown.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/features/widgets/pop_ups/take_photo_pop_up.dart';
import 'package:jai/models/car_color_model.dart';
import 'package:jai/models/car_model.dart';
import 'package:jai/models/image_model.dart';
import 'package:quiver/strings.dart';

class EditCarBottomSheet extends StatefulWidget {
  const EditCarBottomSheet({super.key, required this.car});

  final CarModel car;
  @override
  State<EditCarBottomSheet> createState() => _EditCarBottomSheetState();
}

class _EditCarBottomSheetState extends State<EditCarBottomSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _autoValidate = false;
  final TextEditingController _plateCharactersController =
      TextEditingController();

  final TextEditingController _plateNumberController = TextEditingController();
  bool _plateCharactersNotSet = false;
  bool _imagesNotSet = false;
  int pinLength = 3;
  bool hasError = false;

  final TextEditingController _carTypeController = TextEditingController();

  CarColorModel? _carColor;
  final List<XFile> _images = [];
  final List<int> removedImages = [];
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
        ((_plateNumberController.text.length) < 3) ||
        (_plateNumberController.text.length) > 12) {
      showCustomSnackBar(tr('car_plate_validation'), context, isToast: true);
      return;
    }

    CarsCubit.get(context).editCar(
      carId: widget.car.id,
      type: _carTypeController.text,
      color: _carColor?.id ?? 0,
      removedImages: removedImages,
      plate:
          '${_plateCharactersController.text} ${_plateNumberController.text}',
      images: _images,
    );
  }

  void _removeSelectedImage(index) {
    // if (_uploadedImages.length + _images.length == 1) {
    //   showCustomSnackBar(tr('delete_car_images_validation'), context,
    //       isError: true, isToast: true);
    //   return;
    // }
    setState(() => _images.removeAt(index));
  }

  _removeUploadedImage(int id) {
    // if (_uploadedImages.length == 1) {
    //   showCustomSnackBar(tr('delete_car_images_validation'), context,
    //       isError: true, isToast: true);
    //   return;
    // }
    // CarCubit.get(context).deleteCarImage(id);
    removedImages.add(id);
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
    _plateCharactersController.addListener(_formatInput);
    CarsCubit.get(context).getCarColors();

    _updateControllers(widget.car.plate ?? '');

    _carTypeController.text = widget.car.type ?? '';
    if (_uploadedImages.isEmpty) {
      _uploadedImages.addAll(widget.car.images ?? []);
    }
  }

  void _updateControllers(String input) {
    // Split the input by spaces
    List<String> parts = input.split(' ');

    String characters = '';
    String numbers = '';

    if (parts.length >= 3) {
      characters =
          parts.sublist(0, 3).join(' '); // Join first three parts with space
      numbers = parts.length > 3
          ? parts.sublist(3).join('')
          : ''; // Join remaining parts without space
    } else {
      // If there are fewer than three parts, treat all as characters
      characters = parts.join(' ');
    }
    // Update controllers without triggering listeners again
    _plateCharactersController.value = TextEditingValue(
      text: characters,
      selection: TextSelection.collapsed(offset: characters.length),
    );

    _plateNumberController.value = TextEditingValue(
      text: numbers,
      selection: TextSelection.collapsed(offset: numbers.length),
    );
  }

  void _formatInput() {
    String text = _plateCharactersController.text.replaceAll(' ', '');
    if (text.length > 6) {
      text = text.substring(0, 6);
    }

    String formattedText = text.split('').join(' ');

    _plateCharactersController.value = TextEditingValue(
      text: formattedText,
      selection: TextSelection.collapsed(offset: formattedText.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: BlocConsumer<CarsCubit, CarsStates>(
        listener: (context, state) {
          if (state is EditCarErrorState) {
            showCustomSnackBar(state.message, context,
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
          } else if (state is GetColorsErrorState) {
            showCustomSnackBar(state.message, context, isError: true);
            if (state.statusCode == 401) {
              Navigator.pushAndRemoveUntil(
                  context,
                  CupertinoPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false);
            }
          }
          if (state is GetColorsSuccessState) {
            _carColor = state.colors
                .firstWhereOrNull((data) => data.id == widget.car.color?.id!);
          }
        },
        builder: (context, state) {
          if (state is GetColorsLoadingState) {
            return Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 32.0),
                decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    color: Theme.of(context).cardColor),
                child: const AppProgressBar());
          } else if (state is GetColorsSuccessState) {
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
                          tr('edit_car'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context)
                              .textTheme
                              .bodyLarge
                              ?.copyWith(
                                  fontSize:
                                      Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                                  fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InputFormField(
                            above: true,
                            isShowRequired: true,
                            controller: _carTypeController,
                            readOnly: state is EditCarLoadingState,
                            labelText: tr('car_type'),
                            hintText: tr('enter_car_type'),
                            validator: Validator(
                              rules: [
                                RequiredRule(
                                    validationMessage:
                                        tr('car_type_validation')),
                                MaxLengthRule(25,
                                    validationMessage:
                                        tr('car_type_max_length_validation')),
                              ],
                            ).call,
                          ),
                          const SizedBox(height: 12),
                          SimpleDropDown<CarColorModel>(
                            list: state.colors,
                            above: true,
                            labelText: tr('car_color'),
                            hintText: tr('enter_car_color'),
                            onChanged: (v) {},
                            onSaved: (color) => _carColor = color,
                            value: _carColor,
                            validator: null,
                            // Validator(
                            //   rules: [
                            //     RequiredRule(
                            //         validationMessage:
                            //             tr('car_color_validation')),
                            //   ],
                            // ).call,
                          ),
                          const SizedBox(height: 12),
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
                              const SizedBox(
                                width: 2,
                              ),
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
                          const SizedBox(height: 4),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: InputFormField(
                                  readOnly: state is AddCarLoadingState,
                                  keyboardType: TextInputType.name,
                                  hintText: tr('enter_car_plate_characters'),
                                  controller: _plateCharactersController,
                                  maxLength: 5,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                        RegExp(r"^[a-zA-Z ا-ي]+$"))
                                  ],
                                  validator: Validator(
                                    rules: [
                                      RequiredRule(
                                          validationMessage: tr(
                                              'car_plate_characters_validation')),
                                      MaxLengthRule(5,
                                          validationMessage:
                                              tr('car_plate_validation')),
                                    ],
                                  ).call,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                flex: 5,
                                child: InputFormField(
                                  readOnly: state is AddCarLoadingState,
                                  controller: _plateNumberController,
                                  keyboardType: TextInputType.number,
                                  hintText: tr('enter_car_plate_number'),
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(4)
                                  ],
                                  validator: Validator(
                                    rules: [
                                      RequiredRule(
                                          validationMessage: tr(
                                              'car_plate_numbers_validation')),
                                      MinLengthRule(1,
                                          validationMessage: tr(
                                              'car_plate_max_length_validation')),
                                      // MaxLengthRule(4,
                                      //     validationMessage: tr(
                                      //         'car_plate_max_length_validation')),
                                    ],
                                  ).call,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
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
                                  const SizedBox(
                                    width: 2,
                                  ),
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
                              // Text(
                              //   '${tr('count')}: ${5 - _images.length - _uploadedImages.length}',
                              //   style: Theme.of(context)
                              //       .textTheme
                              //       .displayMedium
                              //       ?.copyWith(
                              //           fontSize: Dimensions.FONT_SIZE_DEFAULT,
                              //           fontWeight: FontWeight.w400),
                              // ),
                            ],
                          ),
                          const SizedBox(height: 4),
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
                                        const SizedBox(width: 7),
                                        Stack(
                                          children: [
                                            CachedNetworkImage(
                                              imageUrl: _uploadedImages[i]
                                                      .imagePath ??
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
                                        const SizedBox(width: 7),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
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
                                    if ((5 -
                                            _images.length -
                                            _uploadedImages.length) >
                                        0) ...{
                                      InkWell(
                                        onTap: _putMultiImage,
                                        child: SvgPicture.asset(
                                          'add_image'.toSvg,
                                          width: 60.w,
                                          height: 48.h,
                                        ),
                                      ),
                                    },
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: SizedBox(
                                        height: 48.h,
                                        child: ListView.builder(
                                          physics:
                                              const BouncingScrollPhysics(),
                                          scrollDirection: Axis.horizontal,
                                          itemCount: _images.length,
                                          itemBuilder:
                                              (BuildContext context, int i) {
                                            return InkWell(
                                              onTap: () =>
                                                  _removeSelectedImage(i),
                                              child: Row(
                                                children: [
                                                  const SizedBox(width: 7),
                                                  Stack(
                                                    children: [
                                                      ClipRRect(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(14),
                                                        child: Image.file(
                                                          File(_images[i].path),
                                                          width: 60.w,
                                                          height: 48.h,
                                                          fit: BoxFit.cover,
                                                        ),
                                                      ),
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .all(4),
                                                        child: Icon(Icons.close,
                                                            color: Theme.of(
                                                                    context)
                                                                .colorScheme
                                                                .secondary),
                                                      )
                                                    ],
                                                  ),
                                                  const SizedBox(width: 7),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                          const SizedBox(height: 10),
                          if (_imagesNotSet && _uploadedImages.isEmpty) ...{
                            const SizedBox(height: 8),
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
                          const SizedBox(height: 20),
                          state is EditCarLoadingState
                              ? Center(
                                  child: const AppProgressBar(),
                                )
                              : Column(
                                  children: [
                                    const SizedBox(height: 20),
                                    CustomButton(
                                      onTap: _submit,
                                      title: tr('save'),
                                    ),
                                    const SizedBox(height: 8),
                                    CustomButton(
                                      onTap: () => Navigator.pop(context),
                                      title: tr('cancel'),
                                      color:
                                          Theme.of(context).colorScheme.surface,
                                      textStyle: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                              fontSize:
                                                  Dimensions.FONT_SIZE_LARGE,
                                              fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 20),
                                  ],
                                ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 38),
                    SizedBox(height: MediaQuery.viewInsetsOf(context).bottom),
                  ],
                ),
              ),
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
