import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:jai/core/utils/dimensions.dart';
import 'package:jai/features/widgets/cards/restaurants/menu_list_item.dart';
import 'package:jai/features/widgets/icon_buttons/close.dart';
import 'package:jai/models/branch_meal_category_model.dart';

class MenuCategoryBottomSheet extends StatelessWidget {
  const MenuCategoryBottomSheet(
      {super.key,
      required this.selectedIndex,
      required this.menus,
      required this.onTab});
  final int selectedIndex;
  final List<BranchMealCategoryModel>? menus;
  final void Function(int)? onTab;
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Container(
        height: MediaQuery.sizeOf(context).height * 5 / 6,
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(16),
          ),
          color: Theme.of(context).cardColor,
        ),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Close(),
                      ],
                    ),
                    Text(
                      tr('menu_categories'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontSize: Dimensions.FONT_SIZE_EXTRA_HIGH_LARGE,
                          fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              ListView.separated(
                padding: EdgeInsets.only(bottom: 80),
                shrinkWrap: true,
                physics: const ClampingScrollPhysics(),
                itemCount: menus?.length ?? 0,
                separatorBuilder: (context, index) => const Divider(),
                itemBuilder: (context, index) {
                  final menu = menus![index];
                  return MenuListItem(
                    key: ValueKey(menu.id),
                    name: menu.name ?? '',
                    onTab: () {
                      onTab!(index);
                      Navigator.of(context).pop();
                    },
                    isSelected: selectedIndex == index,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
