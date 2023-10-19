import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/core/utils/utils.dart';
import 'package:jai/features/widgets/bottom_sheets/add_car_bottom_sheet.dart';
import 'package:jai/features/widgets/buttons/custom_button.dart';
import 'package:jai/features/widgets/cards/base/empty_widget.dart';
import 'package:jai/features/widgets/cards/cars/car_card.dart';
import 'package:jai/features/widgets/data_widgets/custom_snackbar.dart';
import 'package:jai/features/widgets/icon_buttons/back_button.dart';

class MyCarsScreen extends StatefulWidget {
  const MyCarsScreen({super.key, this.selector = false});

  final bool selector;

  @override
  State<MyCarsScreen> createState() => _MyCarsScreenState();
}

class _MyCarsScreenState extends State<MyCarsScreen> {
  int? _selectedIndex;
  late List<CarCard> _cars;

  @override
  void initState() {
    super.initState();
    if (!widget.selector) _getCars();
  }

  _getCars() {
    _cars = [
      CarCard(
        onTap: () {
          _selectedIndex = 0;
          setState(() {});
        },
        onUpdate: () => showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (builder) => const AddCarBottomSheet(updating: true),
        ),
        onDelete: (index) {
          _cars.removeWhere((car) => car.index == index);
          setState(() {});
        },
        index: 0,
        selector: widget.selector,
        selected: _selectedIndex == 0,
      ),
      CarCard(
        onTap: () {
          _selectedIndex = 1;
          setState(() {});
        },
        onUpdate: () => showModalBottomSheet(
          context: context,
          backgroundColor: Colors.transparent,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (builder) => const AddCarBottomSheet(updating: true),
        ),
        onDelete: (index) {
          _cars.removeWhere((car) => car.index == index);
          setState(() {});
        },
        index: 1,
        selector: widget.selector,
        selected: _selectedIndex == 1,
      ),
    ];
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (widget.selector) _getCars();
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
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _cars.isEmpty
                      ? EmptyWidget(
                          height: 400,
                          width: double.infinity,
                          title: tr('empty_cars'),
                          assetPath: 'empty_cars'.toSvg,
                        )
                      : SlidableAutoCloseBehavior(
                          child: Column(
                            children: _cars.map((car) => car).toList(),
                          ),
                        ),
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
                            ? Theme.of(context).textTheme.labelLarge?.copyWith(
                                fontSize: Dimensions.FONT_SIZE_LARGE,
                                fontWeight: FontWeight.w700)
                            : null,
                      ),
                      if (widget.selector) ...{
                        8.ph,
                        CustomButton(
                          onTap: () {
                            if (_selectedIndex == null) {
                              showCustomSnackBar(tr('select_car'), context);
                              return;
                            }
                            Navigator.pop(context, _selectedIndex);
                          },
                          title: tr('continue'),
                        ),
                      },
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}
