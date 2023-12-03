class MealModel {
  int? id;
  String? name;
  String? note;
  num? price;
  num? offerPrice;
  int? statusId;
  String? status;
  int? mealCategoryId;
  int? branchId;
  bool? orderTogether;
  num? processingTime;
  String? imagePath;

  MealModel({
    this.id,
    this.name,
    this.note,
    this.price,
    this.offerPrice,
    this.statusId,
    this.status,
    this.mealCategoryId,
    this.branchId,
    this.orderTogether,
    this.processingTime,
    this.imagePath,
  });

  MealModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    note = json['note'];
    price = json['price'];
    offerPrice = json['offer_price'];
    statusId = json['status_id'];
    processingTime = json['processing_time'];
    mealCategoryId = json['meal_category_id'];
    branchId = json['branch_id'];
    orderTogether = json['order_together'];
    imagePath = json['image_path'];
  }
}
