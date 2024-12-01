import 'package:jai/models/extra_model.dart';
import 'package:jai/models/meal_size_model.dart';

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
  bool? favorite;
  int? processingTime;
  String? imagePath;
  List<MealSizeModel>? sizes;
  List<ExtraModel>? extras;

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
    this.favorite,
    this.orderTogether,
    this.processingTime,
    this.imagePath,
    this.sizes,
    this.extras,
  });

  MealModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    note = json['note'] ?? '';
    price = json['price'];
    offerPrice = json['offer_price'];
    statusId = json['status_id'];
    processingTime = json['processing_time'];
    favorite = json['favourite'];
    mealCategoryId = json['meal_category_id'];
    branchId = json['branch_id'];
    orderTogether = json['order_together'];
    imagePath = json['image_path'];
    if (json['sizes'] != null) {
      sizes = [];
      json['sizes'].forEach((size) => sizes!.add(MealSizeModel.fromJson(size)));
    }
    if (json['extras'] != null) {
      extras = [];
      json['extras'].forEach((extra) {
        if (extra != null) extras!.add(ExtraModel.fromJson(extra));
      });
    }
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MealModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
