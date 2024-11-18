// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'branch_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BranchModel _$BranchModelFromJson(Map<String, dynamic> json) => BranchModel(
      id: (json['id'] as num?)?.toInt(),
      name: json['name'] as String?,
      email: json['email'] as String?,
      phone: json['phone'] as String?,
      logo: json['logo'] as String?,
      supplierDetails: (json['supplier_details'] as List<dynamic>?)
          ?.map((e) => SupplierModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      description: json['description'] as String?,
      addressLat: json['address_lat'] as String?,
      addressLong: json['address_long'] as String?,
      status: (json['status'] as num?)?.toInt(),
      receiving: json['receiving'] as bool?,
      carDelivering: json['car_delivering'] as bool?,
      tableBooking: json['table_booking'] as bool?,
      hasSpecialOffer: json['has_special_offer'] as bool?,
      ratedByMe: json['rated_by_me'] as bool?,
      favourite: json['favourite'] as bool?,
      rates: json['rates'] as num?,
      ratesCount: (json['rates_count'] as num?)?.toInt(),
      processingTime: (json['processing_time'] as num?)?.toInt(),
      coverImages: (json['cover_images'] as List<dynamic>?)
          ?.map((e) => ImageModel.fromJson(e as Map<String, dynamic>))
          .toList(),
    )
      ..invoiceShare = (json['invoiceShare'] as num?)?.toInt()
      ..depositShare = (json['depositShare'] as num?)?.toInt()
      ..proposedShare = (json['proposedShare'] as num?)?.toInt();

Map<String, dynamic> _$BranchModelToJson(BranchModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'email': instance.email,
      'phone': instance.phone,
      'logo': instance.logo,
      'description': instance.description,
      'address_lat': instance.addressLat,
      'address_long': instance.addressLong,
      'status': instance.status,
      'receiving': instance.receiving,
      'rated_by_me': instance.ratedByMe,
      'car_delivering': instance.carDelivering,
      'table_booking': instance.tableBooking,
      'invoiceShare': instance.invoiceShare,
      'depositShare': instance.depositShare,
      'proposedShare': instance.proposedShare,
      'favourite': instance.favourite,
      'has_special_offer': instance.hasSpecialOffer,
      'rates': instance.rates,
      'rates_count': instance.ratesCount,
      'processing_time': instance.processingTime,
      'supplier_details': instance.supplierDetails,
      'cover_images': instance.coverImages,
    };
