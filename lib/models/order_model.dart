import 'package:jai/models/branch_model.dart';
import 'package:jai/models/cancel_reason_model.dart';
import 'package:jai/models/car_model.dart';
import 'package:jai/models/cart_details_model.dart';
import 'package:jai/models/payment_summary_model.dart';

class OrderModel {
  int? id;
  BranchModel? branch;
  int? deliveryTypeId;
  String? deliveryType;
  int? processingTime;
  num? amount;
  int? statusId;
  String? status;
  String? date;
  CancelReasonModel? cancelReason;
  bool? arrived;
  CarModel? car;
  PaymentSummaryModel? paymentSummary;
  String? paid;
  DateTime? createdAt;
  bool? isRefundable;
  List<CartDetails>? details;

  OrderModel(
      {this.id,
      this.branch,
      this.deliveryTypeId,
      this.deliveryType,
      this.processingTime,
      this.date,
      this.amount,
      this.statusId,
      this.status,
      this.cancelReason,
      this.arrived,
      this.createdAt,
      this.car,
      this.isRefundable,
      this.paymentSummary});

  OrderModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    branch =
        json['branch'] != null ? BranchModel.fromJson(json['branch']) : null;
    deliveryTypeId = json['delivery_type_id'];
    deliveryType = json['delivery_type'];
    processingTime = json['processing_time'];
    date = json['date'];
    amount = json['amount'];
    statusId = json['status_id'];
    status = json['status'];
    arrived = json['arrived'];
    paid = json['paid'];
    isRefundable = json['isRefundable'];
    car = json['car'] != null ? CarModel.fromJson(json['car']) : null;
    cancelReason = json['cancel_reason'] != null
        ? CancelReasonModel.fromJson(json['cancel_reason'])
        : null;
    paymentSummary = json['payment_summary'] != null
        ? PaymentSummaryModel.fromJson(json['payment_summary'])
        : null;
    if (json['details'] != null) {
      details = <CartDetails>[];
      json['details'].forEach((detail) {
        details!.add(CartDetails.fromJson(detail));
      });
      createdAt = DateTime.parse(json['created_at']);
    }
  }
}
