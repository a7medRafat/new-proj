import 'package:jai/models/branch_model.dart';
import 'package:jai/models/cart_details_model.dart';

class CartModel {
  int? id;
  BranchModel? branch;
  int? deliveryTypeId;
  String? deliveryType;
  int? carId;
  String? processingTime;
  int? amount;
  List<CartDetails>? details;

  CartModel(
      {this.id,
      this.branch,
      this.deliveryTypeId,
      this.deliveryType,
      this.carId,
      this.processingTime,
      this.amount,
      this.details});

  CartModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    branch =
        json['branch'] != null ? BranchModel.fromJson(json['branch']) : null;
    deliveryTypeId = json['delivery_type_id'];
    deliveryType = json['delivery_type'];
    carId = json['car_id'];
    processingTime = json['processing_time'];
    amount = json['amount'];
    if (json['details'] != null) {
      details = <CartDetails>[];
      json['details'].forEach((v) {
        details!.add(CartDetails.fromJson(v));
      });
    }
  }
}
