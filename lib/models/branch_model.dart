import 'package:jai/models/image_model.dart';
import 'package:jai/models/supplier_model.dart';

class BranchModel {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? logo;
  String? description;
  String? addressLat;
  String? addressLong;
  int? status;
  bool? receiving;
  bool? ratedByMe;
  bool? carDelivering;
  bool? tableBooking;
  int? invoiceShare;
  int? depositShare;
  int? proposedShare;
  String? verifiedEmail;
  bool? favourite;
  bool? hasSpecialOffer;
  num? rates;
  int? ratesCount;
  int? processingTime;
  List<SupplierModel>? supplierDetails;
  List<ImageModel>? coverImages;

  BranchModel(
      {this.id,
      this.name,
      this.email,
      this.phone,
      this.logo,
      this.supplierDetails,
      this.description,
      this.addressLat,
      this.addressLong,
      this.status,
      this.receiving,
      this.carDelivering,
      this.tableBooking,
      // this.bookingFees,
      this.verifiedEmail,
      this.hasSpecialOffer,
      this.ratedByMe,
      this.favourite,
      this.rates,
      this.ratesCount,
      this.processingTime,
      this.coverImages});

  BranchModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    email = json['email'];
    phone = json['phone'];
    logo = json['logo'];
    if (json['supplier_details'] != null) {
      supplierDetails = json['supplier_details'].forEach((supplier) {
        SupplierModel.fromJson(supplier);
      });
    }
    description = json['description'];
    addressLat = json['address_lat'];
    addressLong = json['address_long'];
    depositShare = json['depositShare'];
    invoiceShare = json['invoiceShare'];
    proposedShare = json['proposedShare'];
    status = json['status'];
    receiving = json['receiving'];
    carDelivering = json['car_delivering'];
    tableBooking = json['table_booking'];
    // bookingFees = json['booking_fees'];
    verifiedEmail = json['verified_email'];
    favourite = json['favourite'];
    rates = json['rates'];
    ratesCount = json['rates_count'];
    processingTime = json['processing_time'];
    ratedByMe = json['rated_by_me'];
    hasSpecialOffer = json['has_special_offer'];
    if (json['cover_images'] != null) {
      coverImages = <ImageModel>[];
      json['cover_images'].forEach((v) {
        coverImages!.add(ImageModel.fromJson(v));
      });
    }
  }
}
