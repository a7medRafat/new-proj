import 'package:flutter/material.dart';
import 'package:jai/features/widgets/cards/restaurants/restaurant_card.dart';

class FavouriteRestaurantsView extends StatelessWidget {
  const FavouriteRestaurantsView({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 20),
      children: const [
        RestaurantCard(isFavourite: true),
        RestaurantCard(isFavourite: true),
        RestaurantCard(isFavourite: true),
        RestaurantCard(isFavourite: true),
      ],
    );
  }
}
