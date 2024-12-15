// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:jai/models/car_model.dart';
import 'package:jai/models/cart_details_model.dart';
import 'package:jai/models/coupon_model.dart';
import 'package:jai/models/payment_summary_model.dart';
import 'package:jai/models/supplier_model.dart';

class CartModel {
  int? id;
  List<SupplierModel>? supplierDetails;
  int? branchId;
  int? deliveryTypeId;
  bool? isBranchCarDelivering;
  String? deliveryType;
  int? carId;
  int? processingTime;
  num? amount;
  num? invoiceShare;
  num? discountAmount;
  List<CartDetails>? details;
  CouponModel? coupon;
  CarModel? car;
  PaymentSummaryModel? paymentSummary;
  bool? skipPayment;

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
      this.invoiceShare,
      this.skipPayment,
      this.details});

  CartModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    supplierDetails = [];
    supplierDetails = List.from(json['supplier_details'])
        .map((e) => SupplierModel.fromJson(e))
        .toList();
    branchId = json['branchId'];
    deliveryTypeId = json['delivery_type_id'];
    deliveryType = json['delivery_type'];
    isBranchCarDelivering = json['is_branch_car_delivering'];
    carId = json['car_id'];
    processingTime = json['processing_time'];
    invoiceShare = json['invoiceShare'];
    skipPayment = json['skip_payment'];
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

  CartModel copyWith({
    int? id,
    List<SupplierModel>? supplierDetails,
    int? branchId,
    int? deliveryTypeId,
    bool? isBranchCarDelivering,
    String? deliveryType,
    int? carId,
    int? processingTime,
    num? amount,
    num? invoiceShare,
    num? discountAmount,
    List<CartDetails>? details,
    CouponModel? coupon,
    CarModel? car,
    PaymentSummaryModel? paymentSummary,
    bool? skipPayment,
  }) {
    return CartModel(
      id: id ?? this.id,
      supplierDetails: supplierDetails ?? this.supplierDetails,
      branchId: branchId ?? this.branchId,
      deliveryTypeId: deliveryTypeId ?? this.deliveryTypeId,
      isBranchCarDelivering:
          isBranchCarDelivering ?? this.isBranchCarDelivering,
      deliveryType: deliveryType ?? this.deliveryType,
      carId: carId ?? this.carId,
      processingTime: processingTime ?? this.processingTime,
      amount: amount ?? this.amount,
      invoiceShare: invoiceShare ?? this.invoiceShare,
      discountAmount: discountAmount ?? this.discountAmount,
      details: details ?? this.details,
      coupon: coupon ?? this.coupon,
      car: car ?? this.car,
      paymentSummary: paymentSummary ?? this.paymentSummary,
      skipPayment: skipPayment ?? this.skipPayment,
    );
  }
}
