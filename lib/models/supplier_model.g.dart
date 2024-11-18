// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'supplier_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SupplierModel _$SupplierModelFromJson(Map<String, dynamic> json) =>
    SupplierModel(
      id: (json['supplierCode'] as num?)?.toInt(),
      name: json['supplierName'] as String?,
      depositShare: json['depositShare'] as num?,
      invoiceShare: json['invoiceShare'] as num?,
      proposedShare: json['proposedShare'] as num?,
    );

Map<String, dynamic> _$SupplierModelToJson(SupplierModel instance) =>
    <String, dynamic>{
      'supplierCode': instance.id,
      'supplierName': instance.name,
      'depositShare': instance.depositShare,
      'invoiceShare': instance.invoiceShare,
      'proposedShare': instance.proposedShare,
    };
