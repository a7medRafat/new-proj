import 'package:jai/models/extra_model.dart';
import 'package:jai/models/meal_model.dart';

class CartDetails {
  int? id;
  MealModel? meal;
  int? quantity;
  int? sizeId;
  List<ExtraModel>? extras;

  CartDetails({this.id, this.meal, this.quantity, this.sizeId, this.extras});

  CartDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    meal = json['meal'] != null ? MealModel.fromJson(json['meal']) : null;
    quantity = json['quantity'];
    sizeId = json['size_id'];
    if (json['extras'] != null) {
      extras = <ExtraModel>[];
      json['extras'].forEach((v) {
        extras!.add(ExtraModel.fromJson(v));
      });
    }
  }
}
