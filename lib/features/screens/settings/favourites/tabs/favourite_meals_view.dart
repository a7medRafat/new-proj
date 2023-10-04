import 'package:flutter/material.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_details/menu_view/meal_card.dart';

class FavouriteMealsView extends StatelessWidget {
  const FavouriteMealsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: const [
        MealCard(),
        MealCard(),
        MealCard(),
        MealCard(),
      ],
    );
  }
}
