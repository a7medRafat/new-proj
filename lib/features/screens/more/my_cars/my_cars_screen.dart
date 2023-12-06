import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/cubit/cars/cars_cubit.dart';
import 'package:jai/cubit/cars/cars_states.dart';
import 'package:jai/features/widgets/bottom_sheets/cars/add_car_bottom_sheet.dart';
import 'package:jai/features/widgets/bottom_sheets/cars/edit_car_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/empty_widget.dart';
import 'package:jai/features/widgets/cards/cars/car_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';
import 'package:jai/models/car_model.dart';

class MyCarsScreen extends StatefulWidget {
  const MyCarsScreen({super.key, this.selector = false});

  final bool selector;

  @override
  State<MyCarsScreen> createState() => _MyCarsScreenState();
}

class _MyCarsScreenState extends State<MyCarsScreen> {
  CarModel? _selectedCar;
  late List<CarCard> _cars;

  @override
  void initState() {
    super.initState();
    _getData();
    // if (!widget.selector) _getCars();
  }

  _getData() {
    final CarsCubit cubit = CarsCubit.get(context);
    cubit.getCars();
  }

  // _getCars() {
  //   _cars = [
  //     CarCard(
  //       onTap: () {
  //         _selectedIndex = 0;
  //         setState(() {});
  //       },
  //       onUpdate: () => showModalBottomSheet(
  //         context: context,
  //         backgroundColor: Colors.transparent,
  //         isScrollControlled: true,
  //         useSafeArea: true,
  //         builder: (builder) => const AddCarBottomSheet(updating: true),
  //       ),
  //       onDelete: (index) {
  //         _cars.removeWhere((car) => car.index == index);
  //         setState(() {});
  //       },
  //       index: 0,
  //       selector: widget.selector,
  //       selected: _selectedIndex == 0,
  //     ),
  //     CarCard(
  //       onTap: () {
  //         _selectedIndex = 1;
  //         setState(() {});
  //       },
  //       onUpdate: () => showModalBottomSheet(
  //         context: context,
  //         backgroundColor: Colors.transparent,
  //         isScrollControlled: true,
  //         useSafeArea: true,
  //         builder: (builder) => const AddCarBottomSheet(updating: true),
  //       ),
  //       onDelete: (index) {
  //         _cars.removeWhere((car) => car.index == index);
  //         setState(() {});
  //       },
  //       index: 1,
  //       selector: widget.selector,
  //       selected: _selectedIndex == 1,
  //     ),
  //   ];
  //   setState(() {});
  // }

  @override
  Widget build(BuildContext context) {
    // if (widget.selector) _getCars();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        title: Text(
          tr('my_cars'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
              fontWeight: FontWeight.w700),
        ),
        leading: const Back(),
        elevation: 0,
      ),
      body: LayoutBuilder(builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
                minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              child: BlocConsumer<CarsCubit, CarsStates>(
                listener: (context, state) {
                  if (state is GetCarsErrorState) {
                    showCustomSnackBar(state.error, context, isError: true);
                  } else if (state is DeleteCarErrorState) {
                    showCustomSnackBar(state.error, context, isError: true);
                  } else if (state is DeleteCarSuccessState) {
                    showCustomSnackBar(state.message, context, isError: false);
                  }
                },
                builder: (context, state) {
                  final CarsCubit cubit = CarsCubit.get(context);
                  if (state is GetCarsLoadingState ||
                      state is DeleteCarLoadingState) {
                    return Center(
                      child: Platform.isAndroid
                          ? const CircularProgressIndicator()
                          : const CupertinoActivityIndicator(),
                    );
                  }
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      cubit.cars?.isEmpty ?? true
                          ? EmptyWidget(
                              height: 400,
                              width: double.infinity,
                              title: tr('empty_cars'),
                              assetPath: 'empty_cars'.toSvg,
                            )
                          : SlidableAutoCloseBehavior(
                              child: Column(
                                children: cubit.cars!
                                    .map(
                                      (car) => CarCard(
                                        onTap: () {
                                          _selectedCar = car;
                                          setState(() {});
                                        },
                                        onUpdate: () => showModalBottomSheet(
                                          context: context,
                                          backgroundColor: Colors.transparent,
                                          isScrollControlled: true,
                                          useSafeArea: true,
                                          builder: (builder) =>
                                              EditCarBottomSheet(car: car),
                                        ),
                                        onDelete: cubit.deleteCar,
                                        car: car,
                                        selector: widget.selector,
                                        selected: _selectedCar?.id == car.id,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ),
                      // CarCard(
                      //         onTap: () {
                      //           _selectedIndex = 1;
                      //           setState(() {});
                      //         },
                      //         onUpdate: () => showModalBottomSheet(
                      //           context: context,
                      //           backgroundColor: Colors.transparent,
                      //           isScrollControlled: true,
                      //           useSafeArea: true,
                      //           builder: (builder) => const AddCarBottomSheet(updating: true),
                      //         ),
                      //         onDelete: (index) {
                      //           _cars.removeWhere((car) => car.index == index);
                      //           setState(() {});
                      //         },
                      //         index: 1,
                      //         selector: widget.selector,
                      //         selected: _selectedIndex == 1,
                      //       ),
                      Column(
                        children: [
                          CustomButton(
                            onTap: () => showModalBottomSheet(
                              context: context,
                              backgroundColor: Colors.transparent,
                              isScrollControlled: true,
                              useSafeArea: true,
                              builder: (builder) => const AddCarBottomSheet(),
                            ),
                            title: tr('add_new_car'),
                            color: widget.selector
                                ? Theme.of(context).colorScheme.background
                                : null,
                            textStyle: widget.selector
                                ? Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(
                                        fontSize: Dimensions.FONT_SIZE_LARGE,
                                        fontWeight: FontWeight.w700)
                                : null,
                          ),
                          if (widget.selector) ...{
                            8.ph,
                            CustomButton(
                              onTap: () {
                                if (_selectedCar == null) {
                                  showCustomSnackBar(tr('select_car'), context);
                                  return;
                                }
                                Navigator.pop(context, _selectedCar);
                              },
                              title: tr('continue'),
                            ),
                          },
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      }),
    );
  }
}
