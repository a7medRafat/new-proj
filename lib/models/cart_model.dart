import 'package:jai/models/car_model.dart';
import 'package:jai/models/cart_details_model.dart';
import 'package:jai/models/coupon_model.dart';
import 'package:jai/models/payment_summary_model.dart';
import 'package:jai/models/supplier_model.dart';

class CartModel {
  int? id;
  SupplierModel? supplierDetails;
  int? branchId;
  int? deliveryTypeId;
  bool? isBranchCarDelivering;
  String? deliveryType;
  int? carId;
  String? processingTime;
  num? amount;
  num? discountAmount;
  List<CartDetails>? details;
  CouponModel? coupon;
  CarModel? car;
  PaymentSummaryModel? paymentSummary;

  CartModel(
      {this.id,
      this.supplierDetails,
      this.branchId,
      this.deliveryTypeId,
      this.deliveryType,
      this.isBranchCarDelivering,
      this.carId,
      this.processingTime,
      this.amount,
      this.discountAmount,
      this.paymentSummary,
      this.coupon,
      this.car,
      this.details});

  CartModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    if (json['supplier_details'] != null) {
      supplierDetails = SupplierModel.fromJson(json['supplier_details']);
    }
    branchId = json['branchId'];
    deliveryTypeId = json['delivery_type_id'];
    deliveryType = json['delivery_type'];
    isBranchCarDelivering = json['is_branch_car_delivering'];
    carId = json['car_id'];
    processingTime = json['processing_time'];
    amount = json['amount'];
    discountAmount = json['discount'];
    if (json['details'] != null) {
      details = <CartDetails>[];
      json['details'].forEach((v) {
        details!.add(CartDetails.fromJson(v));
      });
    }
    if (json['car'] != null) {
      car = CarModel.fromJson(json['car']);
    }
    if (json['payment_summary'] != null) {
      paymentSummary = PaymentSummaryModel.fromJson(json['payment_summary']);
    }
    if (json['coupon'] != null) {
      coupon = CouponModel.fromJson(json['coupon']);
    }
  }
}
