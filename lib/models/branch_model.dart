import 'package:jai/models/image_model.dart';
import 'package:jai/models/supplier_model.dart';
import 'package:json_annotation/json_annotation.dart';

part 'branch_model.g.dart';

@JsonSerializable()
class BranchModel {
  int? id;
  String? name;
  String? email;
  String? phone;
  String? logo;
  String? description;
  @JsonKey(name: 'address_lat')
  String? addressLat;
  @JsonKey(name: 'address_long')
  String? addressLong;
  int? status;
  bool? receiving;
  @JsonKey(name: 'rated_by_me')
  bool? ratedByMe;
  @JsonKey(name: 'car_delivering')
  bool? carDelivering;
  @JsonKey(name: 'table_booking')
  bool? tableBooking;
  int? invoiceShare;
  int? depositShare;
  int? proposedShare;
  @JsonKey(name: 'favourite')
  bool? favorite;
  @JsonKey(name: 'has_special_offer')
  bool? hasSpecialOffer;
  num? rates;
  @JsonKey(name: 'rates_count')
  int? ratesCount;
  @JsonKey(name: 'processing_time')
  int? processingTime;
  @JsonKey(name: 'supplier_details')
  List<SupplierModel>? supplierDetails;
  @JsonKey(name: 'cover_images')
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
      this.hasSpecialOffer,
      this.ratedByMe,
      this.favorite,
      this.rates,
      this.ratesCount,
      this.processingTime,
      this.coverImages});

  factory BranchModel.fromJson(Map<String, dynamic> json) =>
      _$BranchModelFromJson(json);

  Map<String, dynamic> toJson() => _$BranchModelToJson(this);
}
