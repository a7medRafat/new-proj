import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:jai/core/utils/colors.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/core/widgets/app_progress_bar.dart';
import 'package:jai/cubit/cars/cars_cubit.dart';
import 'package:jai/cubit/cars/cars_states.dart';
import 'package:jai/features/screens/auth/login_screen.dart';
import 'package:jai/features/widgets/bottom_sheets/cars/add_car_bottom_sheet.dart';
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

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CarsCubit()..getCars(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: ColorsManager.scaffoldBackgroundColor,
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
                padding:
                    const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                child: BlocConsumer<CarsCubit, CarsStates>(
                  listener: (context, state) {
                    if (state is GetCarsErrorState) {
                      showCustomSnackBar(state.message, context, isError: true);
                      if (state.statusCode == 401) {
                        Navigator.pushAndRemoveUntil(
                            context,
                            CupertinoPageRoute(
                                builder: (_) => const LoginScreen()),
                            (route) => false);
                      }
                    } else if (state is DeleteCarErrorState) {
                      showCustomSnackBar(state.message, context, isError: true);
                      if (state.statusCode == 401) {
                        Navigator.pushAndRemoveUntil(
                            context,
                            CupertinoPageRoute(
                                builder: (_) => const LoginScreen()),
                            (route) => false);
                      }
                    } else if (state is DeleteCarSuccessState) {
                      showCustomSnackBar(state.message, context,
                          isError: false);
                    }
                  },
                  builder: (context, state) {
                    final CarsCubit cubit = context.read<CarsCubit>();
                    if (state is GetCarsLoadingState ||
                        state is DeleteCarLoadingState) {
                      return const AppProgressBar();
                    } else {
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
                                  child: ListView.separated(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  physics: const ClampingScrollPhysics(),
                                  itemCount: cubit.cars?.length ?? 0,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox.shrink(),
                                  itemBuilder: (context, index) {
                                    final car = cubit.cars![index];
                                    return CarCard(
                                      key: ValueKey(car.id),
                                      car: car,
                                      onTap: () {
                                        _selectedCar = car;
                                        setState(() {});
                                      },
                                      onDelete: cubit.deleteCar,
                                      selector: widget.selector,
                                      selected: _selectedCar?.id == car.id,
                                    );
                                  },
                                )),
                          Column(
                            children: [
                              CustomButton(
                                onTap: () => showModalBottomSheet(
                                  context: context,
                                  backgroundColor: Colors.transparent,
                                  isScrollControlled: true,
                                  useSafeArea: true,
                                  builder: (builder) => BlocProvider.value(
                                    value: context.read<CarsCubit>(),
                                    child: const AddCarBottomSheet(),
                                  ),
                                ),
                                title: tr('add_new_car'),
                                color: widget.selector
                                    ? ColorsManager.surface
                                    : null,
                                textStyle: widget.selector
                                    ? Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                            fontSize:
                                                Dimensions.FONT_SIZE_LARGE,
                                            fontWeight: FontWeight.w700)
                                    : null,
                              ),
                              if (widget.selector) ...{
                                const SizedBox(height: 8),
                                CustomButton(
                                  onTap: () {
                                    if (_selectedCar == null) {
                                      showCustomSnackBar(
                                          tr('select_car'), context);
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
                    }
                  },
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
