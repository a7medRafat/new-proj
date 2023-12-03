class MealSizeModel {
  int? id;
  String? name;
  num? price;
  num? offerPrice;
  int? mealId;

  MealSizeModel({
    this.id,
    this.name,
    this.price,
    this.offerPrice,
    this.mealId,
  });

  MealSizeModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    price = json['price'];
    offerPrice = json['offer_price'];
    mealId = json['meal_id'];
  }
}
