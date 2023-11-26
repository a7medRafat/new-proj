class MealModel {
  int? id;
  String? name;
  String? note;
  String? price;
  String? offerPrice;
  String? status;
  String? mealCategoryId;
  String? branchId;
  String? orderTogether;

  MealModel(
      {this.id,
      this.name,
      this.note,
      this.price,
      this.offerPrice,
      this.status,
      this.mealCategoryId,
      this.branchId,
      this.orderTogether});

  MealModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    note = json['note'];
    price = json['price'];
    offerPrice = json['offer_price'];
    status = json['status'];
    mealCategoryId = json['meal_category_id'];
    branchId = json['branch_id'];
    orderTogether = json['order_together'];
  }
}
