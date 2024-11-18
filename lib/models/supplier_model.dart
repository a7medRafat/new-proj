import 'package:json_annotation/json_annotation.dart';

part 'supplier_model.g.dart';

@JsonSerializable()
class SupplierModel {
  @JsonKey(name: 'supplierCode')
  int? id;
  @JsonKey(name: 'supplierName')
  String? name;
  num? depositShare;
  num? invoiceShare;
  num? proposedShare;

  SupplierModel(
      {this.id,
      this.name,
      this.depositShare,
      this.invoiceShare,
      this.proposedShare});

  factory SupplierModel.fromJson(Map<String, dynamic> json) =>
      _$SupplierModelFromJson(json);

  Map<String, dynamic> toJson() => _$SupplierModelToJson(this);
}
