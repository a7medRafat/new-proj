import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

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
  TimeOfDay? processingTime;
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
    // String timeString = "00:30:00"; // Your time string

    // Duration timeDuration = Duration.parse("0:$timeString"); // Parse the duration
    //
    // print(timeDuration);
    processingTime = TimeOfDay.fromDateTime(DateTime.parse(
        '${DateFormat('y-MM-dd').format(DateTime.now())} ${json['processing_time']}'));
    status = json['status'];
    mealCategoryId = json['meal_category_id'];
    branchId = json['branch_id'];
    orderTogether = json['order_together'];
  }
}
