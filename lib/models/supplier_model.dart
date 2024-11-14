class SupplierModel {
  int? id;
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

  SupplierModel.fromJson(Map<String, dynamic> json) {
    id = json['supplierCode'];
    name = json['supplierName'];
    depositShare = json['depositShare'];
    invoiceShare = json['invoiceShare'];
    proposedShare = json['proposedShare'];
  }
}
