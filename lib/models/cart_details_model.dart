import 'package:jai/models/extra_model.dart';
import 'package:jai/models/meal_model.dart';

class CartDetails {
  int? id;
  MealModel? meal;
  int? quantity;
  int? sizeId;
  String? size;
  String? notes;
  num? price;
  List<ExtraModel>? extras;

  CartDetails(
      {this.id,
      this.meal,
      this.price,
      this.quantity,
      this.sizeId,
      this.notes,
      this.size,
      this.extras});

  CartDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    meal = json['meal'] != null ? MealModel.fromJson(json['meal']) : null;
    quantity = json['quantity'];
    price = json['price'];
    notes = json['notes'];
    size = json['size'];
    sizeId = json['size_id'];
    if (json['extras'] != null) {
      extras = <ExtraModel>[];
      json['extras'].forEach((v) {
        extras!.add(ExtraModel.fromJson(v));
      });
    }
  }
}
