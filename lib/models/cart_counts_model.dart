import 'package:jai/models/extra_model.dart';
import 'package:jai/models/meal_size_model.dart';

class CartCountsModel {
  int? itemsCount;
  num? amount;

  CartCountsModel({
    this.itemsCount,
    this.amount,
  });

  CartCountsModel.fromJson(Map<String, dynamic> json) {
    itemsCount = json['items_count'];
    amount = json['amount'];
  }
}
